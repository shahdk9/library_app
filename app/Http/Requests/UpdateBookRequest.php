<?php

namespace App\Http\Requests;

use Illuminate\Contracts\Validation\ValidationRule;
use Illuminate\Foundation\Http\FormRequest;

class UpdateBookRequest extends FormRequest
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
        'name'        => 'sometimes|required|string|max:255',
        'author'      => 'sometimes|required|string|max:255',
        'pages'       => 'sometimes|nullable|integer|min:1|max:100000',
        'description_ar' => 'sometimes|nullable|string|max:5000',
        'description_en' => 'sometimes|nullable|string|max:5000',
        'price'       => 'sometimes|required|numeric|min:0.01|max:99999999.99',
        'quantity'    => 'sometimes|required|integer|max:1000000|min:'.$this->route('book')->reserved_quantity,
        'category_id' => 'sometimes|required|exists:categories,id',
        'image' => 'sometimes|image|mimes:jpg,jpeg,png,webp|max:2048',
    ];
}
}
