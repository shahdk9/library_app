<?php

namespace App\Http\Requests;

use Illuminate\Foundation\Http\FormRequest;

class CompletePaymentRequest extends FormRequest
{
    public function authorize(): bool
    {
        return app()->environment('local', 'testing');
    }

    public function rules(): array
    {
        return [
            'card_holder' => [
                'required',
                'string',
                'max:100',
            ],

            'card_number' => [
                'required',
                'string',
                'digits:16',
                'in:4242424242424242,4000000000000002,4000000000009995',
            ],

            'expiry_date' => [
                'required',
                'string',
                'regex:/^(0[1-9]|1[0-2])\/[0-9]{2}$/',//اختصار ل regular expression يستخدم لتحديد شكل النص المقبول
            ],

            'cvv' => [
                'required',
                'string',
                'digits:3',
            ],
        ];
    }
}
