<?php

namespace Database\Seeders;

use App\Models\TestCard;
use Illuminate\Database\Seeder;

class TestCardSeeder extends Seeder
{
    public function run(): void
    {
        $cards = [
            ['card_number' => '4242424242424242', 'balance' => 100, 'is_active' => true],
            ['card_number' => '4000000000009995', 'balance' => 5, 'is_active' => true],
            ['card_number' => '4000000000000002', 'balance' => 100, 'is_active' => false],
        ];

        foreach ($cards as $card) {
            TestCard::updateOrCreate(
                ['card_number' => $card['card_number']],
                [
                    'expiry_date' => '12/30',
                    'cvv' => '123',
                    'balance' => $card['balance'],
                    'is_active' => $card['is_active'],
                ]
            );
        }
    }
}
