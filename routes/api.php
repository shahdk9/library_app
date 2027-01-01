<?php

use App\Http\Controllers\AuthController;
use App\Http\Controllers\BookController;
use App\Http\Controllers\BorrowRequestController;
use App\Http\Controllers\CartController;
use App\Http\Controllers\CategoryController;
use App\Http\Controllers\FavoriteController;
use App\Http\Controllers\NotificationController;
use App\Http\Controllers\PasswordResetController;
use App\Http\Controllers\PointTransactionController;
use App\Http\Controllers\ReportController;
use Illuminate\Support\Facades\Route;
use App\Http\Controllers\AdminUserController;

Route::middleware('throttle:10,1')->group(function () {
    Route::post('/register', [AuthController::class, 'register']);
    Route::post('/login', [AuthController::class, 'login']);
    Route::post('/forgot-password', [PasswordResetController::class, 'sendCode']);
    Route::post('/reset-password', [PasswordResetController::class, 'reset']);
});

Route::get('/categories', [CategoryController::class, 'index']);
Route::get('/categories/{category}', [CategoryController::class, 'show']);
Route::get('/books', [BookController::class, 'index']);
Route::get('/books/recent', [BookController::class, 'recentlyAdded']);
Route::get('/books/{book}', [BookController::class, 'show']);

Route::middleware('auth:sanctum')->group(function () {
    Route::get('/me', [AuthController::class, 'me']);
    Route::post('/logout', [AuthController::class, 'logout']);

    Route::get('/favorites', [FavoriteController::class, 'index']);
    Route::post('/favorites/{book}', [FavoriteController::class, 'store']);
    Route::delete('/favorites/{book}', [FavoriteController::class, 'destroy']);

    Route::get('/cart', [CartController::class, 'index']);
    Route::post('/cart', [CartController::class, 'store']);
    Route::delete('/cart', [CartController::class, 'clear']);
    Route::post('/cart/checkout', [CartController::class, 'checkout']);
    Route::patch('/cart/{cart}', [CartController::class, 'update']);
    Route::delete('/cart/{cart}', [CartController::class, 'destroy']);

    Route::get('/notifications', [NotificationController::class, 'index']);
    Route::patch('/notifications/read-all', [NotificationController::class, 'markAllAsRead']);
    Route::patch('/notifications/{notification}/read', [NotificationController::class, 'markAsRead']);

    Route::get('/points', [PointTransactionController::class, 'index']);

    Route::get('/borrow-requests', [BorrowRequestController::class, 'index']);
    Route::post('/borrow-requests', [BorrowRequestController::class, 'store']);
    Route::get('/borrow-requests/{borrowRequest}', [BorrowRequestController::class, 'show']);
    Route::patch('/borrow-requests/{borrowRequest}/status', [BorrowRequestController::class, 'updateStatus']);
    Route::patch('/borrow-requests/{borrowRequest}/receive', [BorrowRequestController::class, 'confirmReceipt']);
    Route::post('/borrow-requests/{borrowRequest}/pay-with-points', [BorrowRequestController::class, 'payWithPoints']);
    Route::post('/borrow-requests/{borrowRequest}/payments', [BorrowRequestController::class, 'initiatePayment']);
    Route::post('/borrow-requests/{borrowRequest}/payments/{payment}/complete', [BorrowRequestController::class, 'completePayment']);

    Route::middleware('owner')->group(function () {
        Route::post('/categories', [CategoryController::class, 'store']);
        Route::patch('/categories/{category}', [CategoryController::class, 'update']);
        Route::delete('/categories/{category}', [CategoryController::class, 'destroy']);

        Route::post('/books', [BookController::class, 'store']);
        Route::patch('/books/move', [BookController::class, 'moveBooks']);
        Route::patch('/books/{book}', [BookController::class, 'update']);
        Route::delete('/books', [BookController::class, 'destroy']);

        Route::patch('/borrow-requests/{borrowRequest}/items/{item}/return', [BorrowRequestController::class, 'returnBook']);

        Route::get('/reports/borrowed-books', [ReportController::class, 'borrowedBooks']);
        Route::get('/reports/borrow-requests', [ReportController::class, 'borrowRequests']);
        Route::get('/users', [AdminUserController::class, 'index']);
    });
});
