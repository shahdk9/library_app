<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

class BorrowRequestItem extends Model
{
    use HasFactory;

    protected $fillable = [
        'borrow_request_id',
        'book_id',
        'due_date',
        'quantity',
        'unit_price',
        'returned_at',
    ];

    protected function casts(): array
    {
        return [
            'due_date' => 'date',
            'returned_at' => 'datetime',
            'reminded_at' => 'datetime',
            'unit_price' => 'decimal:2',
            'returned_quantity' => 'integer',
        ];
    }

    public function borrowRequest(): BelongsTo
    {
        return $this->belongsTo(BorrowRequest::class);
    }

    public function book(): BelongsTo
    {
        return $this->belongsTo(Book::class);
    }

    public function pointTransactions(): HasMany
    {
        return $this->hasMany(PointTransaction::class);
    }
}
