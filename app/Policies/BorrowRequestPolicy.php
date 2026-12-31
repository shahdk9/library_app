<?php

namespace App\Policies;

use App\Models\BorrowRequest;
use App\Models\User;

class BorrowRequestPolicy
{
    /**
     * Determine whether the user can view any models.
     */
    public function viewAny(User $user): bool
    {
        return false;
    }

    /**
     * Determine whether the user can view the model.
     */
    public function view(User $user, BorrowRequest $borrowRequest): bool
    {
        return $user->role === 'owner'
            || $borrowRequest->user_id === $user->id;
    }

    /**
     * Determine whether the user can create models.
     */
    public function create(User $user): bool
    {
        return false;
    }

    /**
     * Determine whether the user can update the model.
     */
    public function updateStatus(
        User $user,
        BorrowRequest $borrowRequest,
        string $status
    ): bool {

        if ($borrowRequest->status !== 'preparing') {
            return false;
        }

        if ($status === 'sent') {
            return $user->role === 'owner'
                && $borrowRequest->payment_status === 'paid';
        }

        if ($status === 'cancelled') {
            return $borrowRequest->payment_status === 'unpaid'
                && (
                    $user->role === 'owner'
                    || $borrowRequest->user_id === $user->id
                );
        }

        return false;
    }

    public function initiatePayment(
        User $user,
        BorrowRequest $borrowRequest
    ): bool {
        return $borrowRequest->user_id === $user->id
            && $borrowRequest->status === 'preparing'
            && $borrowRequest->payment_status === 'unpaid';
    }

    public function completePayment(
        User $user,
        BorrowRequest $borrowRequest
    ): bool {
        return $this->initiatePayment($user, $borrowRequest);
    }

    public function payWithPoints(
        User $user,
        BorrowRequest $borrowRequest
    ): bool {
        return $this->initiatePayment($user, $borrowRequest);
    }

    /**
     * Determine whether the user can delete the model.
     */
    public function delete(User $user, BorrowRequest $borrowRequest): bool
    {
        return false;
    }

    /**
     * Determine whether the user can restore the model.
     */
    public function restore(User $user, BorrowRequest $borrowRequest): bool
    {
        return false;
    }

    /**
     * Determine whether the user can permanently delete the model.
     */
    public function forceDelete(User $user, BorrowRequest $borrowRequest): bool
    {
        return false;
    }

    public function confirmReceipt(User $user, BorrowRequest $borrowRequest): bool
    {
        return $borrowRequest->user_id === $user->id
            && $borrowRequest->status === 'sent';
    }

    public function returnBook(
        User $user,
        BorrowRequest $borrowRequest
    ): bool {
        return $user->role === 'owner'
            && $borrowRequest->status === 'received';
    }
}
