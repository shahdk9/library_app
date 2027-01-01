<?php

namespace App\Services;

use App\Models\TestCard;
use Carbon\Carbon;//مكتبة للتعامل مع التاريخ والوقت

class FakePaymentGateway
{
    public function processPayment(array $card, float $amount): string
    {
        //للتحقق من صلاحية تاريخ البطاقة
        // ! هي لتصفرلي الشهر والسنة القدام لحتى ما نضيف شي قديم ويصير ايرور
        $expiryDate = Carbon::createFromFormat(
            '!m/y',
            $card['expiry_date']
        )->endOfMonth();

        if ($expiryDate->isPast()) {
            return 'expired_card';
        }

        $testCard = TestCard::where('card_number', $card['card_number'])
            ->lockForUpdate()
            ->first();

        if (
            ! $testCard ||
            $testCard->cvv !== $card['cvv'] ||
            $testCard->expiry_date !== $card['expiry_date']
        ) {
            return 'invalid_card';
        }

        if (! $testCard->is_active) {
            return 'declined';
        }

        $balanceInCents = (int) round((float) $testCard->balance * 100);
        $amountInCents = (int) round($amount * 100);

        if ($balanceInCents < $amountInCents) {
            return 'insufficient_funds';
        }

        $testCard->update([
            'balance' => ($balanceInCents - $amountInCents) / 100,
        ]);

        return 'successful';
    }
}
