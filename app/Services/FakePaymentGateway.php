<?php

namespace App\Services;
use Carbon\Carbon;//مكتبة للتعامل مع التاريخ والوقت

class FakePaymentGateway
{
    private const CARDS = [
        '4242424242424242' => 'successful',
        '4000000000000002' => 'declined',
        '4000000000009995' => 'insufficient_funds',
    ];

    public function processPayment(array $card): string
    {
        $cardNumber = $card['card_number'];
        //للتحقق من صلاحية تاريخ البطاقة
        // ! هي لتصفرلي الشهر والسنة القدام لحتى ما نضيف شي قديم ويصير ايرور
        $expiryDate = Carbon::createFromFormat(
            '!m/y',
            $card['expiry_date']
        )->endOfMonth();

        if ($expiryDate->isPast()) {
            return 'expired_card';
        }

        return self::CARDS[$cardNumber] ?? 'invalid_card';
    }
}
