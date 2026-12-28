<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class BorrowRequestResource extends JsonResource
{
    /**
     * Transform the resource into an array.
     *
     * @return array<string, mixed>
     */
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'user' => $this->when(//هون مشان اذا المستخدم كان يوزر عادي تختفي معلوماته من الريسبونس
                $request->user()->role === 'owner',
                fn () => $this->whenLoaded('user', fn ($user) => [//اذ محملة بالكونترولر جبلي معلومات اليوزر واذا لاء معناها ماني بحاجتن لا تجيبن
                    'id' => $user->id,
                    'name' => $user->name,
                    'mobile' => $user->mobile,
                ])
            ),
            'status' => $this->status,
            'payment_status' => $this->payment_status,
            'total_amount' => $this->items->sum(
                fn ($item) => $item->unit_price * $item->quantity
            ),
            'location' => $this->location,
            'payment_method' => $this->payment_method,
            'created_at' => $this->created_at,
            'items' => BorrowRequestItemResource::collection(
                $this->whenLoaded('items')
            ),
        ];
    }
}
