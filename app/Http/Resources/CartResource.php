<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class CartResource extends JsonResource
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
             // هي بتحسب السعر تبع الجزئي بتضرب سعر الكتاب بالكمية اللي بدي اخدها منه 
            'subtotal' => $this->whenLoaded('book', function () {
                return $this->book->price * $this->quantity;
            }),

            'book' => new BookResource($this->whenLoaded('book')),
        ];
    }
}
