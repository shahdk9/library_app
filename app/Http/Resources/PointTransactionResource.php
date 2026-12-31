<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class PointTransactionResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'borrow_request_id' => $this->borrow_request_id,
            'borrow_request_item_id' => $this->borrow_request_item_id,
            'type' => $this->type,
            'points' => $this->points,
            'created_at' => $this->created_at,
        ];
    }
}
