<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class BorrowRequestItemResource extends JsonResource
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
            'quantity' => $this->quantity,
            'returned_quantity' => $this->returned_quantity,
            'remaining_quantity' => $this->quantity - $this->returned_quantity,
            'unit_price' => $this->unit_price,
            'due_date' => $this->due_date->format('Y-m-d'),
            'returned_at' => $this->returned_at,

            'book' => new BookResource($this->whenLoaded('book')),

        ];
    }
}
