<?php

namespace App\Http\Requests;

use Illuminate\Contracts\Validation\ValidationRule;
use Illuminate\Foundation\Http\FormRequest;

class StoreBookRequest extends FormRequest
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
        'name'        => 'required|string|max:255',
        'author'      => 'required|string|max:255',
        'pages'       => 'nullable|integer|min:1|max:100000',
        'description_ar' => 'nullable|string|max:5000',
        'description_en' => 'nullable|string|max:5000',
        'price'       => 'required|numeric|min:0.01|max:99999999.99',
        'quantity'    => 'required|integer|min:0|max:1000000',
        'category_id' => 'required|exists:categories,id',
        'image'       => 'nullable|image|mimes:jpg,jpeg,png,webp|max:2048',
    ];
}
}
