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
            'status' => $this->status,
            'payment_status' => $this->payment_status,
            'total_amount' => $this->items->sum(
                fn ($item) => $item->unit_price * $item->quantity
            ),
            'location' => $this->location,
            'payment_method' => $this->payment_method,
            'created_at' => $this->created_at,
            'user' => $this->whenLoaded('user', fn () => [
                'id' => $this->user->id,
                'name' => $this->user->name,
                'mobile' => $this->user->mobile,
            ]),
            'items' => BorrowRequestItemResource::collection(
                $this->whenLoaded('items')
            ),
        ];
    }
}
