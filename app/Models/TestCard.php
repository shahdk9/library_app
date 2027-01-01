<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class TestCard extends Model
{
    protected $fillable = [
        'card_number',
        'expiry_date',
        'cvv',
        'balance',
        'is_active',
    ];

    protected function casts(): array
    {
        return [
            'balance' => 'decimal:2',
            'is_active' => 'boolean',
        ];
    }
}
