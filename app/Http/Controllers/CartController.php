<?php

namespace App\Http\Controllers;

use App\Http\Requests\StoreCartRequest;
use App\Http\Resources\CartResource;
use App\Models\Book;
use App\Models\Cart;
use App\Models\User;
use App\Notifications\NewOrderNotification;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Notification;
use Illuminate\Validation\ValidationException;
use App\Http\Requests\StoreBorrowRequest;
use App\Http\Resources\BorrowRequestResource;


use App\Models\BorrowRequestItem;

class CartController extends Controller
{
    public function index(Request $request)
    {
        $items = Cart::with('book.category')
            ->where('user_id', $request->user()->id)
            ->get();

        $totalAmount = $items->sum(
            fn ($item) => $item->book->price * $item->quantity
        );

        return CartResource::collection($items)
            ->additional([
                'message' => 'Cart retrieved successfully.',
                'total_amount' => $totalAmount,
            ]);
    }

    public function store(StoreCartRequest $request)
    {
        $data = $request->validated();

        $userId = $request->user()->id;

        $item = DB::transaction(function () use ($data, $userId) {

            $book = Book::where('id', $data['book_id'])
                ->lockForUpdate()
                ->firstOrFail();

            $item = Cart::where('user_id', $userId)
                ->where('book_id', $book->id)
                ->lockForUpdate()
                ->first();

            $newQuantity = ($item?->quantity ?? 0) + $data['quantity'];

            $availableQuantity = $book->quantity - $book->reserved_quantity;

            if ($newQuantity > $availableQuantity) {
                throw ValidationException::withMessages([
                    'quantity' => 'The requested quantity exceeds the available stock.',
                ]);
            }

            if ($item) {
                $item->update([
                    'quantity' => $newQuantity,
                ]);
            } else {
                $item = Cart::create([
                    'user_id' => $userId,
                    'book_id' => $book->id,
                    'quantity' => $newQuantity,
                ]);
            }

            return $item;
        });

        $item->load('book.category');

        return (new CartResource($item))
            ->additional([
                'message' => 'Book added to cart successfully.',
            ])
            ->response()
            ->setStatusCode($item->wasRecentlyCreated ? 201 : 200);
    }

    public function update(Request $request, Cart $cart)
    {
        $data = $request->validate([
            'quantity' => ['required', 'integer', 'min:1'],
        ]);

        $userId = $request->user()->id;

        abort_unless($cart->user_id === $userId, 403);

        $item = DB::transaction(function () use ($cart, $data, $userId) {

            $book = Book::where('id', $cart->book_id)
                ->lockForUpdate()
                ->firstOrFail();

            $item = Cart::where('id', $cart->id)
                ->where('user_id', $userId)
                ->lockForUpdate()
                ->firstOrFail();

            $availableQuantity = $book->quantity - $book->reserved_quantity;

            if ($data['quantity'] > $availableQuantity) {
                throw ValidationException::withMessages([
                    'quantity' => 'The requested quantity exceeds the available stock.',
                ]);
            }

            $item->update([
                'quantity' => $data['quantity'],
            ]);

            return $item;
        });

        $item->load('book.category');

        return (new CartResource($item))
            ->additional([
                'message' => 'Cart item updated successfully.',
            ]);
    }

    public function destroy(Request $request, Cart $cart)
    {
        abort_unless($cart->user_id === $request->user()->id, 403);

        $cart->delete();

        return response()->json([
            'message' => 'Book removed from cart successfully.',
        ]);
    }

    public function clear(Request $request)
    {
        Cart::where('user_id', $request->user()->id)->delete();

        return response()->json([
            'message' => 'Cart cleared successfully.',
        ]);
    }

    public function checkout(StoreBorrowRequest $request)
    {
        $data = $request->validated();

        $user = $request->user();

        $borrowRequest = DB::transaction(function () use ($data, $user) {

            $requestedBooks = collect($data['books'])->keyBy(
                fn ($book) => (int) $book['id']
            );

            $books = Book::whereIn('id', $requestedBooks->keys())
                ->orderBy('id')
                ->lockForUpdate()
                ->get()
                ->keyBy('id');

            $items = Cart::where('user_id', $user->id)
                ->orderBy('book_id')
                ->lockForUpdate()
                ->get();

            if ($items->isEmpty()) {
                throw ValidationException::withMessages([
                    'cart' => 'Your cart is empty.',
                ]);
            }

            if ($items->count() !== $requestedBooks->count()
                || $requestedBooks->count() !== count($data['books'])) {
                throw ValidationException::withMessages([
                    'cart' => 'Your cart has changed. Please review it again.',
                ]);
            }

            $borrowRequest = $user->borrowRequests()->create([
                'location' => $data['location'],
            ]);

            foreach ($items as $item) {

                $bookData = $requestedBooks->get($item->book_id);

                if (
                    ! $bookData ||
                    (int) $bookData['quantity'] !== (int) $item->quantity
                ) {
                    throw ValidationException::withMessages([
                        'cart' => 'Your cart has changed. Please review it again.',
                    ]);
                }

                $book = $books->get($item->book_id);

                if (! $book) {
                    throw ValidationException::withMessages([
                        'books' => 'One of the requested books is no longer available.',
                    ]);
                }

                $availableQuantity = $book->quantity - $book->reserved_quantity;

                if ($item->quantity > $availableQuantity) {
                    throw ValidationException::withMessages([
                        'books' => "The requested quantity for {$book->name} is not available.",
                    ]);
                }

                BorrowRequestItem::create([
                    'borrow_request_id' => $borrowRequest->id,
                    'book_id' => $book->id,
                    'quantity' => $item->quantity,
                    'unit_price' => $book->price,
                    'due_date' => $bookData['due_date'],
                ]);
            }

            Cart::where('user_id', $user->id)
                ->whereIn('id', $items->pluck('id'))
                ->delete();

            Notification::send(
                User::where('role', 'owner')->get(),
                new NewOrderNotification($borrowRequest)
            );

            return $borrowRequest;

        }, 3);

        $borrowRequest->refresh();
        $borrowRequest->load('items.book.category');

        return (new BorrowRequestResource($borrowRequest))
            ->additional([
                'message' => 'Borrow request created successfully.',
            ])
            ->response()
            ->setStatusCode(201);
    }
}
