<?php

namespace App\Http\Requests;

use Illuminate\Foundation\Http\FormRequest;

class StoreBorrowRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    public function rules(): array
    {
        return [
            'location' => ['required', 'string', 'max:255'],

            'payment_method' => ['required', 'string', 'max:255'],

            'books' => ['required', 'array', 'min:1'],

            'books.*.id' => [
                'required',
                'integer',
                'distinct',
                'exists:books,id',
            ],

            'books.*.quantity' => [
                'required',
                'integer',
                'min:1',
            ],

            'books.*.due_date' => [
                'required',
                'date',
                'after:today',
            ],
        ];
    }
}