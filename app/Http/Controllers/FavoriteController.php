<?php

namespace App\Http\Controllers;

use App\Http\Resources\BookResource;
use App\Models\Book;
use Illuminate\Http\Request;

class FavoriteController extends Controller
{
    public function index(Request $request)
    {
        $favorites = $request->user()->favorites()
            ->with('book.category')
            ->latest('id')
            ->get();

        return BookResource::collection($favorites->pluck('book'))
            ->additional([
                'message' => 'Favorites retrieved successfully.',
            ]);
    }

    public function store(Request $request, Book $book)
    {
        $favorite = $request->user()->favorites()->firstOrCreate([
            'book_id' => $book->id,
        ]);

        return response()->json([
            'message' => 'Book added to favorites.',
        ], $favorite->wasRecentlyCreated ? 201 : 200);
    }

    public function destroy(Request $request, Book $book)
    {
        $request->user()->favorites()
            ->where('book_id', $book->id)
            ->delete();

        return response()->json([
            'message' => 'Book removed from favorites.',
        ], 200);
    }
}
