<?php

namespace App\Http\Requests;

use Illuminate\Contracts\Validation\ValidationRule;
use Illuminate\Foundation\Http\FormRequest;

class IndexBooksRequest extends FormRequest
{
    /**
     * Determine if the user is authorized to make this request.
     */
   public function authorize(): bool
{
    return true;
}

public function rules(): array
{
    return [
        'search'      => 'sometimes|nullable|string|max:255',
        'category_id' => 'sometimes|integer|exists:categories,id',
        'per_page'    => 'sometimes|integer|min:1|max:100',
    ];
}
}
