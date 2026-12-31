<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class PointTransaction extends Model
{
    use HasFactory;

    protected $fillable = [
        'user_id',
        'borrow_request_id',
        'borrow_request_item_id',
        'type',
        'points',
    ];

    protected function casts(): array
    {
        return [
            'points' => 'decimal:4',
        ];
    }

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }

    public function borrowRequest(): BelongsTo
    {
        return $this->belongsTo(BorrowRequest::class);
    }

    public function borrowRequestItem(): BelongsTo
    {
        return $this->belongsTo(BorrowRequestItem::class);
    }
}