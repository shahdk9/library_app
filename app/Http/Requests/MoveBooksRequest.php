<?php

namespace App\Http\Requests;

use Illuminate\Contracts\Validation\ValidationRule;
use Illuminate\Foundation\Http\FormRequest;

class MoveBooksRequest extends FormRequest
{
    /**
     * Determine if the user is authorized to make this request.
     */
    public function authorize(): bool
    {
        return true;
    }

    /**
     * Get the validation rules that apply to the request.
     *
     * @return array<string, ValidationRule|array<mixed>|string>
     */
    public function rules(): array
{
    return [
        'books' => ['required', 'array', 'min:1'],

        'books.*.id' => [
            'required',
            'integer',
            'distinct',
            'exists:books,id',
        ],

        'books.*.category_id' => [
            'required',
            'integer',
            'exists:categories,id',
        ],
    ];
}
}
