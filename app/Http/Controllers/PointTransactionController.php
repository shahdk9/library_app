<?php

namespace App\Http\Controllers;

use App\Http\Resources\PointTransactionResource;
use Illuminate\Http\Request;

class PointTransactionController extends Controller
{
    public function index(Request $request)
    {
        $validated = $request->validate([
            'per_page' => ['sometimes', 'integer', 'min:1', 'max:100'],
        ]);

        $perPage = $validated['per_page'] ?? 10;

        $user = $request->user();

        $transactions = $user->pointTransactions()
            ->latest()
            ->orderByDesc('id')
            ->paginate($perPage);

        return PointTransactionResource::collection($transactions)
            ->additional([
                'points_balance' => $user->points_balance,
                'message' => 'Point transactions retrieved successfully.',
            ]);
    }
}
