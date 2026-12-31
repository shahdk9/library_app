<?php

namespace App\Services;

use App\Models\BorrowRequest;
use App\Models\BorrowRequestItem;
use App\Models\User;
use Illuminate\Validation\ValidationException;

class PointService
{
    private const EARN_RATE = 10;

    private const DAILY_PENALTY = 20;

    private const MAX_PENALTY = 100;

    private function calculatePoints(
        BorrowRequestItem $item,
        int $quantity
    ): float {

        // حساب النقاط الأساسية قبل الخصم
        $basePoints = ($item->unit_price * $quantity) / self::EARN_RATE;

        // التاريخ يلي لازم يرجع فيه
        $dueDate = $item->due_date->copy()->startOfDay(); // اخدت نسخة منه لحتى ما عدل عالاساسي
        // تاريخ الارجاع الفعلي
        $returnDate = now()->startOfDay();

        // حساب عدد أيام التأخير
        $lateDays = max(0, (int) $dueDate->diffInDays($returnDate, false)); // false لاخد الفرق مع اشارته سواء مودب او سالب

        // حساب الخصم
        $penaltyPercentage = min(self::MAX_PENALTY, $lateDays * self::DAILY_PENALTY);

        // حساب عدد النقاط المخصومة
        $deductedPoints = ($basePoints * $penaltyPercentage) / 100;

        // إرجاع النقاط النهائية
        return round($basePoints - $deductedPoints, 4);
    }

    public function awardPoints(
        BorrowRequest $borrowRequest,
        BorrowRequestItem $item,
        int $quantity
    ): void {

        if (
            $borrowRequest->payment_status !== 'paid' ||
            $borrowRequest->payment_method === 'points'
        ) {
            return;
        }

        // حساب النقاط المستحقة
        $points = $this->calculatePoints($item, $quantity);

        if ($points <= 0) {
            return;
        }

        // بجيب المستخدم
        $user = User::where('id', $borrowRequest->user_id)
            ->lockForUpdate()
            ->firstOrFail();

        // زيادة النقاط
        $user->increment('points_balance', $points);

        // هون بسجل حركة النقاط السجل يعني
        $user->pointTransactions()->create([
            'borrow_request_id' => $borrowRequest->id,
            'borrow_request_item_id' => $item->id,
            'type' => 'earn',
            'points' => $points,
        ]);
    }

    public function redeemPoints(
        BorrowRequest $borrowRequest,
        int $amountInCents
    ): void {

        if ($amountInCents <= 0) {
            throw ValidationException::withMessages([
                'points' => 'The payment amount must be greater than zero.',
            ]);
        }
        //هون عم حول المبلغ لعدد النقاط المطلوبة
        $requiredPoints = sprintf(
            '%d.%02d',
            intdiv($amountInCents, 100),
            $amountInCents % 100
        );

        $user = User::where('id', $borrowRequest->user_id)
            ->lockForUpdate()
            ->firstOrFail();

        $updated = User::where('id', $user->id)
            ->where('points_balance', '>=', $requiredPoints)
            ->decrement('points_balance', $requiredPoints);

        if (! $updated) {
            throw ValidationException::withMessages([
                'points' => 'Insufficient points balance.',
            ]);
        }

        $user->pointTransactions()->create([
            'borrow_request_id' => $borrowRequest->id,
            'borrow_request_item_id' => null,
            'type' => 'redeem',
            'points' => $requiredPoints,
        ]);
    }
}
