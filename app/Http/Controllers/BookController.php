<?php

namespace App\Http\Controllers;

use App\Http\Requests\IndexBooksRequest;
use App\Http\Requests\MoveBooksRequest;
use App\Http\Requests\StoreBookRequest;
use App\Http\Requests\UpdateBookRequest;
use App\Http\Requests\DestroyBookRequest;
use App\Http\Resources\BookResource;
use App\Models\Book;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Storage;
use Illuminate\Support\Facades\Log;

class BookController extends Controller
{
    public function index(IndexBooksRequest $request)
    {
        $validated = $request->validated();
        $perPage = $validated['per_page'] ?? 10;

        $query = Book::with('category');

        if (isset($validated['search'])) {
            $search = '%'.$validated['search'].'%';

            $query->where(function ($query) use ($search) {
                $query->where('name', 'LIKE', $search)
                    ->orWhere('author', 'LIKE', $search)
                    ->orWhereHas('category', function ($query) use ($search) {
                        $query->where('name_ar', 'LIKE', $search)
                            ->orWhere('name_en', 'LIKE', $search);
                    });
            });
        }

        if (isset($validated['category_id'])) {
            $query->where('category_id', $validated['category_id']);
        }

        $books = $query->paginate($perPage);

        return BookResource::collection($books)
            ->additional([
                'message' => 'Books retrieved successfully.',
            ]);
    }

    public function store(StoreBookRequest $request)
    {
        $validated = $request->validated();

        $imagePath = null;

        if ($request->hasFile('image')) {
            $imagePath = $request->file('image')->store('books_cover', 'public');
        }

        $validated['image'] = $imagePath;

        try {
            $book = Book::create($validated);
        } catch (\Throwable $exception) {
            if ($imagePath) {
                Storage::disk('public')->delete($imagePath);
            }

            throw $exception;
        }

        return (new BookResource($book))
            ->additional([
                'message' => 'Book created successfully.',
            ])
            ->response()
            ->setStatusCode(201);
    }

    public function show(Book $book)
    {
        $book->load('category');

        return new BookResource($book);
    }

    public function update(UpdateBookRequest $request, Book $book)
    {
        $validated = $request->validated();

        $oldImagePath = $book->image;

        $newImagePath = null;

        try {

            if ($request->hasFile('image')) {
                $newImagePath = $request->file('image')->store('books_cover', 'public');

                if (! $newImagePath) {
                    throw new \RuntimeException('Image upload failed.');
                }

                $validated['image'] = $newImagePath;
            }

            $book->update($validated);

            if ($newImagePath && $oldImagePath) {
                Storage::disk('public')->delete($oldImagePath);
            }
            
             $book->load('category');

    
            return (new BookResource($book))
                ->additional([
                    'message' => 'Book updated successfully.',
                ]);

        } catch (\Throwable $exception) {

            
            if ($newImagePath) {
                Storage::disk('public')->delete($newImagePath);
            }

            throw $exception;
        }
    }


public function destroy(DestroyBookRequest $request)
{
    $validated = $request->validated();

    // Normalize IDs
    $ids = isset($validated['id'])
        ? [$validated['id']]
        : $validated['ids'];

    // Find existing books
    $books = Book::whereIn('id', $ids)->get();

    // Identify missing IDs
    $foundIds = $books->pluck('id')->toArray();

    $notFoundIds = array_values(
        array_diff($ids, $foundIds)
    );

    $deletableBooks = [];
    $failedBooks = [];

    // Check deletion conditions
    foreach ($books as $book) {

        if ($book->borrowRequestItems()->exists()) {
            $failedBooks[] = [
                'id' => $book->id,
                'reason' => 'Book has borrowing history.',
            ];

            continue;
        }

        if ($book->cartItems()->exists()) {
            $failedBooks[] = [
                'id' => $book->id,
                'reason' => 'Book exists in users carts.',
            ];

            continue;
        }

        $deletableBooks[] = $book;
    }

    // Get IDs of books that can be deleted
    $deletedIds = collect($deletableBooks)
        ->pluck('id')
        ->toArray();
        
    if (empty($deletedIds)) {

        $statusCode = empty($notFoundIds) ? 409 : 404;

        return response()->json([
            'message' => 'No books could be deleted.',
            'failed_books' => $failedBooks,
            'not_found_ids' => $notFoundIds,
        ], $statusCode);
    }    

    // Delete database records
    DB::transaction(function () use ($deletableBooks) {

        foreach ($deletableBooks as $book) {
            $book->favorites()->delete();

            $book->delete();
        }

    });

    // Delete images after successful transaction
    foreach ($deletableBooks as $book) {

        if ($book->image) {

            try {
                $deleted = Storage::disk('public')
                    ->delete($book->image);

                if (! $deleted) {
                    Log::error('Failed to delete book image.', [
                        'book_id' => $book->id,
                        'image' => $book->image,
                    ]);
                }

            } catch (\Throwable $exception) {

                Log::error('Exception while deleting book image.', [
                    'book_id' => $book->id,
                    'image' => $book->image,
                    'error' => $exception->getMessage(),
                ]);
            }
        }
    }

    return response()->json([
        'message' => 'Book deletion process completed.',
        'deleted_ids' => $deletedIds,
        'failed_books' => $failedBooks,
        'not_found_ids' => $notFoundIds,
    ],200);
}

    public function moveBooks(MoveBooksRequest $request)
    {
        $validated = $request->validated();

        $books = $validated['books'];

        DB::transaction(function () use ($books) {

            foreach ($books as $bookData) {

                $book = Book::find($bookData['id']);

                $book->update([
                    'category_id' => $bookData['category_id'],
                ]);
            }

        });

        return response()->json([
            'message' => 'Books moved successfully.',
        ], 200);
    }
    public function recentlyAdded()
{
    $books = Book::with('category')
        ->latest('created_at')
        ->orderByDesc('id')
        ->limit(10)
        ->get();

    return BookResource::collection($books)
        ->additional([
            'message' => 'Recently added books retrieved successfully.',
        ]);
}
}
