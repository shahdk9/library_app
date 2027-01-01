<?php

namespace App\Http\Controllers;

use App\Http\Requests\CompletePaymentRequest;
use App\Http\Requests\IndexBorrowRequest;
use App\Http\Requests\ReturnBookRequest;
use App\Http\Requests\StoreBorrowRequest;
use App\Http\Requests\UpdateBorrowRequestStatus;
use App\Http\Resources\BorrowRequestItemResource;
use App\Http\Resources\BorrowRequestResource;
use App\Models\Book;
use App\Models\BorrowRequest;
use App\Models\BorrowRequestItem;
use App\Models\Payment;
use App\Models\User;
use App\Notifications\NewOrderNotification;
use App\Notifications\OrderSentNotification;
use App\Services\FakePaymentGateway;
use App\Services\PointService;
use Illuminate\Foundation\Auth\Access\AuthorizesRequests;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Notification;
use Illuminate\Support\Str;
use Illuminate\Validation\ValidationException;

class BorrowRequestController extends Controller
{
    use AuthorizesRequests;

    /**
     * Display a listing of the resource.
     */
    public function index(IndexBorrowRequest $request)
    {
        $validated = $request->validated();

        $perPage = $validated['per_page'] ?? 10;

        $query = BorrowRequest::with('items.book.category');

        if ($request->user()->role === 'owner') {
            $query->with('user:id,name,mobile');
        } else {
            $query->where('user_id', $request->user()->id);
        }

        $borrowRequests = $query->latest()->paginate($perPage);

        return BorrowRequestResource::collection($borrowRequests)
            ->additional([
                'message' => 'Borrow requests retrieved successfully.',
            ]);
    }

    /**
     * Store a newly created resource in storage.
     */
    public function store(StoreBorrowRequest $request)
    {
        $data = $request->validated();

        $books = $data['books'];
        // انسيت بس بحذف عن طريقها العنصر اللي بمررلها يا كبرامتر
        unset($data['books']);

        $borrowRequest = DB::transaction(function () use ($request, $data, $books) {

            $borrowRequest = $request->user()->borrowRequests()->create($data);

            foreach ($books as $bookData) {
                $book = Book::findOrFail($bookData['id']);

                $availableQuantity = $book->quantity - $book->reserved_quantity;

                if ($availableQuantity < $bookData['quantity']) {
                    throw ValidationException::withMessages([
                        'books' => "The requested quantity for {$book->name} is not available.",
                    ]);
                }

                BorrowRequestItem::create([
                    'borrow_request_id' => $borrowRequest->id,
                    'book_id' => $bookData['id'],
                    'quantity' => $bookData['quantity'],
                    'due_date' => $bookData['due_date'],
                    'unit_price' => $book->price,

                ]);
            }

            Notification::send(
                User::where('role', 'owner')->get(),
                new NewOrderNotification($borrowRequest)
            );

            return $borrowRequest;
        });
        $borrowRequest->refresh();
        $borrowRequest->load('items.book.category');

        return (new BorrowRequestResource($borrowRequest))
            ->response()
            ->setStatusCode(201);
    }

    /**
     * Display the specified resource.
     */
    public function show(BorrowRequest $borrowRequest)
    {
        $this->authorize('view', $borrowRequest);

        $borrowRequest->load('items.book.category');

        if (request()->user()->role === 'owner') {
            $borrowRequest->load('user:id,name,mobile');
        }

        return new BorrowRequestResource($borrowRequest);
    }

    public function updateStatus(
        UpdateBorrowRequestStatus $request,
        BorrowRequest $borrowRequest
    ) {
        $status = $request->validated('status');

        $this->authorize('updateStatus', [$borrowRequest, $status]);

        $borrowRequest = DB::transaction(function () use ($borrowRequest, $status) {

            $borrowRequest = BorrowRequest::where('id', $borrowRequest->id)
                ->lockForUpdate()
                ->firstOrFail();

            if ($borrowRequest->status !== 'preparing') {
                throw ValidationException::withMessages([
                    'status' => 'This borrow request can no longer be updated.',
                ]);
            }

            if (
                $status === 'cancelled' &&
                $borrowRequest->payment_status === 'paid'
            ) {
                throw ValidationException::withMessages([
                    'status' => 'A paid borrow request cannot be cancelled.',
                ]);
            }

            if ($status === 'sent') {

                if ($borrowRequest->payment_status !== 'paid') {
                    throw ValidationException::withMessages([
                        'payment_status' => 'The borrow request must be paid before sending.',
                    ]);
                }

                $borrowRequest->load('items');

                foreach ($borrowRequest->items->sortBy('book_id') as $item) {

                    $book = Book::where('id', $item->book_id)
                        ->lockForUpdate()
                        ->firstOrFail();

                    if (
                        $book->quantity < $item->quantity ||
                        $book->reserved_quantity < $item->quantity
                    ) {
                        throw ValidationException::withMessages([
                            'books' => "Insufficient stock or reserved quantity for {$book->name}.",
                        ]);
                    }

                    $book->decrement('quantity', $item->quantity);
                    $book->decrement('reserved_quantity', $item->quantity);
                }
            }

            $borrowRequest->update([
                'status' => $status,
            ]);

            if ($status === 'sent') {
                $borrowRequest->user->notify(new OrderSentNotification($borrowRequest));
            }

            return $borrowRequest;
        });

        $borrowRequest->load('items.book.category');

        if ($request->user()->role === 'owner') {
            $borrowRequest->load('user:id,name,mobile');
        }

        return new BorrowRequestResource($borrowRequest);
    }

    public function confirmReceipt(BorrowRequest $borrowRequest)
    {
        $this->authorize('confirmReceipt', $borrowRequest);

        $borrowRequest = DB::transaction(function () use ($borrowRequest) {

            $borrowRequest = BorrowRequest::where('id', $borrowRequest->id)
                ->lockForUpdate()
                ->firstOrFail();

            if ($borrowRequest->status !== 'sent') {
                throw ValidationException::withMessages([
                    'status' => 'This borrow request cannot be confirmed as received.',
                ]);
            }

            $borrowRequest->update([
                'status' => 'received',
            ]);

            return $borrowRequest;
        });

        $borrowRequest->load('items.book.category');

        return new BorrowRequestResource($borrowRequest);
    }

    public function initiatePayment(BorrowRequest $borrowRequest)
    {
        $this->authorize('initiatePayment', $borrowRequest);

        $payment = DB::transaction(function () use ($borrowRequest) {

            $borrowRequest = BorrowRequest::where('id', $borrowRequest->id)
                ->lockForUpdate()
                ->firstOrFail();

            $this->authorize('initiatePayment', $borrowRequest);

            if ($borrowRequest->payment_status === 'paid') {
                throw ValidationException::withMessages([
                    'payment' => 'This borrow request has already been paid.',
                ]);
            }

            $payments = $borrowRequest->payments()
                ->lockForUpdate()
                ->get();

            if ($payments->contains('status', 'successful')) {
                throw ValidationException::withMessages([
                    'payment' => 'A successful payment already exists.',
                ]);
            }

            $pendingPayment = $payments->firstWhere('status', 'pending');

            if ($pendingPayment) {
                return $pendingPayment;
            }

            $borrowRequest->load('items');

            $amountInCents = $borrowRequest->items->sum(
                fn ($item) => (int) round((float) $item->unit_price * 100)
                    * $item->quantity
            );

            if ($amountInCents <= 0) {
                throw ValidationException::withMessages([
                    'payment' => 'The payment amount must be greater than zero.',
                ]);
            }

            return $borrowRequest->payments()->create([
                'transaction_reference' => (string) Str::uuid(),
                'status' => 'pending',
                'amount' => $amountInCents / 100,
            ]);
        });

        return response()->json([
            'message' => 'Payment attempt created successfully.',
            'payment' => $payment,
        ], $payment->wasRecentlyCreated ? 201 : 200);
    }

    public function completePayment(
        CompletePaymentRequest $request,
        FakePaymentGateway $gateway,
        BorrowRequest $borrowRequest,
        Payment $payment
    ) {
        $this->authorize('completePayment', $borrowRequest);

        $card = $request->validated();

        $data = DB::transaction(function () use (
            $borrowRequest,
            $payment,
            $gateway,
            $card
        ) {
            $borrowRequest = BorrowRequest::where('id', $borrowRequest->id)
                ->lockForUpdate()
                ->firstOrFail();

            $this->authorize('completePayment', $borrowRequest);

            $payment = $borrowRequest->payments()
                ->where('id', $payment->id)
                ->lockForUpdate()
                ->firstOrFail();

            if ($payment->status !== 'pending') {
                throw ValidationException::withMessages([
                    'payment' => 'This payment attempt has already been processed.',
                ]);
            }

            if (! $this->checkAvailability($borrowRequest)) {
                $result = 'out_of_stock';
            } else {
                $result = $gateway->processPayment($card, (float) $payment->amount);
            }

            $success = $result === 'successful';

            $payment->update([
                'status' => $success ? 'successful' : 'failed',
            ]);

            if ($success) {
                $this->reserveBooks($borrowRequest);

                $borrowRequest->payment_status = 'paid';
                $borrowRequest->payment_method = 'card';

                $borrowRequest->save();
            }

            return [
                'payment' => $payment,
                'result' => $result,
            ];
        });

        // match=switch
        return response()->json([
            'message' => match ($data['result']) {
                'successful' => 'Payment completed successfully.',
                'declined' => 'Your card was declined.',
                'insufficient_funds' => 'Insufficient funds.',
                'expired_card' => 'Your card has expired.',
                'invalid_card' => 'Invalid card.',
                'out_of_stock' => 'Some requested books are no longer available.',
                default => 'Payment failed.',
            },
            'result' => $data['result'],
            'payment' => $data['payment'],
        ], 200);
    }

    public function payWithPoints(
        BorrowRequest $borrowRequest,
        PointService $pointService
    ) {
        $this->authorize('payWithPoints', $borrowRequest);

        $borrowRequest = DB::transaction(function () use (
            $borrowRequest,
            $pointService
        ) {
        
            $borrowRequest = BorrowRequest::where('id', $borrowRequest->id)
                ->lockForUpdate()
                ->firstOrFail();

            // إعادة التحقق من الصلاحيات
            $this->authorize('payWithPoints', $borrowRequest);

            
            $payments = $borrowRequest->payments()
                ->lockForUpdate()
                ->get();

            if ($payments->contains('status', 'successful')) {
                throw ValidationException::withMessages([
                    'payment' => 'A successful payment already exists.',
                ]);
            }

            
            if (! $this->checkAvailability($borrowRequest)) {
                throw ValidationException::withMessages([
                    'books' => 'Some requested books are no longer available.',
                ]);
            }

            // حساب قيمة الطلب
            $amountInCents = $borrowRequest->items->sum(
                fn ($item) => (int) round((float) $item->unit_price * 100)
                    * $item->quantity
            );

            // خصم النقاط وتسجيل حركة الاستبدال
            $pointService->redeemPoints(
                $borrowRequest,
                $amountInCents
            );

            // حجز الكتب
            $this->reserveBooks($borrowRequest);

            // إغلاق محاولات البطاقة التجريبية المعلقة
            $borrowRequest->payments()
                ->where('status', 'pending')
                ->update([
                    'status' => 'failed',
                ]);

            // تسجيل عملية الدفع الناجحة
            $borrowRequest->payments()->create([
                'transaction_reference' => (string) Str::uuid(),
                'status' => 'successful',
                'amount' => $amountInCents / 100,
            ]);

            // تحديث حالة الطلب وطريقة الدفع
            $borrowRequest->payment_status = 'paid';
            $borrowRequest->payment_method = 'points';

            $borrowRequest->save();

            return $borrowRequest;
        });

        $borrowRequest->load('items.book.category');

        return (new BorrowRequestResource($borrowRequest))
            ->additional([
                'message' => 'Payment with points completed successfully.',
            ]);
    }

    public function returnBook(
        ReturnBookRequest $request,
        BorrowRequest $borrowRequest,
        BorrowRequestItem $item,
        PointService $pointService
    ) {
        $this->authorize('returnBook', $borrowRequest);

        $quantity = (int) $request->validated('quantity');

        $item = DB::transaction(function () use (
            $borrowRequest,
            $item,
            $quantity,
            $pointService
        ) {
            $borrowRequest = BorrowRequest::where('id', $borrowRequest->id)
                ->lockForUpdate()
                ->firstOrFail();

            $this->authorize('returnBook', $borrowRequest);

            $item = $borrowRequest->items()
                ->where('id', $item->id)
                ->lockForUpdate()
                ->firstOrFail();

            $remainingQuantity = $item->quantity - $item->returned_quantity;

            if ($quantity > $remainingQuantity) {
                throw ValidationException::withMessages([
                    'quantity' => 'The returned quantity exceeds the remaining quantity.',
                ]);
            }

            $book = Book::where('id', $item->book_id)
                ->lockForUpdate()
                ->firstOrFail();

            $book->increment('quantity', $quantity);

            $item->returned_quantity += $quantity;

            if ($item->returned_quantity === (int) $item->quantity) {
                $item->returned_at = now();
            }

            $item->save();

            $pointService->awardPoints(
                $borrowRequest,
                $item,
                $quantity
            );

            return $item;
        });

        $item->load('book.category');

        return (new BorrowRequestItemResource($item))
            ->additional([
                'message' => 'Books returned successfully.',
            ]);
    }

    private function checkAvailability(BorrowRequest $borrowRequest): bool
    {
        $borrowRequest->load([
            'items.book' => fn ($query) => $query
                ->orderBy('id')
                ->lockForUpdate(),
        ]);

        foreach ($borrowRequest->items as $item) {

            $book = $item->book;

            $availableQuantity = $book->quantity - $book->reserved_quantity;

            if ($availableQuantity < $item->quantity) {
                return false;
            }
        }

        return true;
    }

    private function reserveBooks(BorrowRequest $borrowRequest): void
    {
        foreach ($borrowRequest->items as $item) {
            $item->book->increment(
                'reserved_quantity',
                $item->quantity
            );
        }
    }
}
