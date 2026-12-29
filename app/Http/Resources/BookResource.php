<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class BookResource extends JsonResource
{
    /**
     * Transform the resource into an array.
     *
     * @return array<string, mixed>
     */
    public function toArray(Request $request): array
{
    return [
        'id'          => $this->id,
        'name'        => $this->name,
        'author'      => $this->author,
        'pages'       => $this->pages,
        'description_ar' => $this->description_ar,
        'description_en' => $this->description_en,
        'price'       => $this->price,
        'quantity'    => $this->quantity,
        'available_quantity' => $this->quantity - $this->reserved_quantity,

        'category'    => [
            'id'      => $this->category->id,
            'name_ar' => $this->category->name_ar,
            'name_en' => $this->category->name_en,
        ],

        'created_at'  => $this->created_at,
        'updated_at'  => $this->updated_at,
        //asset تحول مسار الصورة من string الى رابط url
        'image'       => $this->image
             ? asset('storage/' . $this->image)
             : null,
    ];
}
}
