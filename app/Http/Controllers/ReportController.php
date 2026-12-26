<?php

namespace App\Http\Controllers;

use App\Http\Requests\ReportRequest;
use App\Models\BorrowRequest;
use App\Models\BorrowRequestItem;

class ReportController extends Controller
{
    public function borrowedBooks(ReportRequest $request)
    {
        $period = $request->validated();

        $requestIds = BorrowRequest::createdBetween($period['from'], $period['to'])
            ->whereIn('status', ['sent', 'received'])
            ->pluck('id');

        $items = BorrowRequestItem::with('book')
            ->whereIn('borrow_request_id', $requestIds)
            ->get();

        $books = $items->groupBy('book_id')
            ->map(fn ($bookItems) => [
                'id' => $bookItems->first()->book->id,
                'name' => $bookItems->first()->book->name,
                'author' => $bookItems->first()->book->author,
                'borrowed_quantity' => $bookItems->sum('quantity'),
            ])
            ->sortByDesc('borrowed_quantity')
            ->values();

        return response()->json([
            'message' => 'Borrowed books report retrieved successfully.',
            'data' => [
                'from' => $period['from'],
                'to' => $period['to'],
                'total_borrowed' => $items->sum('quantity'),
                'books' => $books,
            ],
        ]);
    }

    public function borrowRequests(ReportRequest $request)
    {
        $period = $request->validated();

        $borrowRequests = BorrowRequest::createdBetween($period['from'], $period['to'])
            ->with('items')
            ->get();

        $paidRequests = $borrowRequests
            ->where('payment_status', 'paid')
            ->where('status', '!=', 'cancelled');

        $paidAmount = $paidRequests->sum(
            fn ($borrowRequest) => $borrowRequest->items->sum(
                fn ($item) => $item->unit_price * $item->quantity
            )
        );

        return response()->json([
            'message' => 'Borrow requests report retrieved successfully.',
            'data' => [
                'from' => $period['from'],
                'to' => $period['to'],
                'total_requests' => $borrowRequests->count(),
                'by_status' => [
                    'preparing' => $borrowRequests->where('status', 'preparing')->count(),
                    'sent' => $borrowRequests->where('status', 'sent')->count(),
                    'received' => $borrowRequests->where('status', 'received')->count(),
                    'cancelled' => $borrowRequests->where('status', 'cancelled')->count(),
                ],
                'paid_requests' => $paidRequests->count(),
                'paid_amount' => round($paidAmount, 2),
            ],
        ]);
    }
}
