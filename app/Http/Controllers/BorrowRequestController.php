<?php

namespace App\Http\Controllers;

use App\Http\Requests\IndexBorrowRequest;
use App\Http\Requests\StoreBorrowRequest;
use App\Http\Requests\UpdateBorrowRequestStatus;
use App\Http\Resources\BorrowRequestResource;
use App\Models\Book;
use App\Models\BorrowRequest;
use App\Models\BorrowRequestItem;
use Illuminate\Foundation\Auth\Access\AuthorizesRequests;
use Illuminate\Support\Facades\DB;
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

        $query = BorrowRequest::with('items.book');

        if ($request->user()->role !== 'admin') {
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

                if ($book->quantity < $bookData['quantity']) {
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

            return $borrowRequest;
        });
        $borrowRequest->load('items.book');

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

        $borrowRequest->load('items.book');

        return new BorrowRequestResource($borrowRequest);
    }

    /**
     * Remove the specified resource from storage.
     */
    public function destroy(Book $book)
    {
        //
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

            if ($status === 'sent') {

                if ($borrowRequest->payment_status !== 'paid') {
                    throw ValidationException::withMessages([
                        'payment_status' => 'The borrow request must be paid before sending.',
                    ]);
                }

                $borrowRequest->load('items');

                foreach ($borrowRequest->items as $item) {

                    $book = Book::where('id', $item->book_id)
                        ->lockForUpdate()
                        ->firstOrFail();

                    if ($book->quantity < $item->quantity) {
                        throw ValidationException::withMessages([
                            'books' => "The requested quantity for {$book->name} is not available.",
                        ]);
                    }

                    $book->decrement('quantity', $item->quantity);
                }
            }

            $borrowRequest->update([
                'status' => $status,
            ]);

            return $borrowRequest;
        });

        $borrowRequest->load('items.book');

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

        $borrowRequest->load('items.book');

        return new BorrowRequestResource($borrowRequest);
    }

    public function initiatePayment(BorrowRequest $borrowRequest)
    {
        $this->authorize('initiatePayment', $borrowRequest);

        $payment = DB::transaction(function () use ($borrowRequest) {

            $borrowRequest = BorrowRequest::where('id', $borrowRequest->id)
                ->lockForUpdate()
                ->firstOrFail();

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

            if ($payments->contains('status', 'pending')) {
                throw ValidationException::withMessages([
                    'payment' => 'There is already a pending payment attempt.',
                ]);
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
        ], 201);
    }
}
