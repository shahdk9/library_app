<?php

use App\Http\Controllers\AuthController;
use App\Http\Controllers\BookController;
use App\Http\Controllers\BorrowRequestController;
use App\Http\Controllers\CategoryController;
use App\Http\Controllers\PasswordResetController;
use Illuminate\Support\Facades\Route;

Route::middleware('throttle:10,1')->group(function () {
    Route::post('/register', [AuthController::class, 'register']);
    Route::post('/login', [AuthController::class, 'login']);
    Route::post('/forgot-password', [PasswordResetController::class, 'sendCode']);
    Route::post('/reset-password', [PasswordResetController::class, 'reset']);
});

Route::get('/categories', [CategoryController::class, 'index']);
Route::get('/categories/{category}', [CategoryController::class, 'show']);
Route::get('/books', [BookController::class, 'index']);
Route::get('/books/{book}', [BookController::class, 'show']);

Route::middleware('auth:sanctum')->group(function () {
    Route::get('/me', [AuthController::class, 'me']);
    Route::post('/logout', [AuthController::class, 'logout']);

    Route::get('/borrow-requests', [BorrowRequestController::class, 'index']);
    Route::post('/borrow-requests', [BorrowRequestController::class, 'store']);
    Route::get('/borrow-requests/{borrowRequest}', [BorrowRequestController::class, 'show']);
    Route::patch('/borrow-requests/{borrowRequest}/status', [BorrowRequestController::class, 'updateStatus']);
    Route::patch('/borrow-requests/{borrowRequest}/receive', [BorrowRequestController::class, 'confirmReceipt']);
    Route::post('/borrow-requests/{borrowRequest}/payments', [BorrowRequestController::class, 'initiatePayment']);

    Route::middleware('owner')->group(function () {
        Route::post('/categories', [CategoryController::class, 'store']);
        Route::patch('/categories/{category}', [CategoryController::class, 'update']);
        Route::delete('/categories/{category}', [CategoryController::class, 'destroy']);

        Route::post('/books', [BookController::class, 'store']);
        Route::patch('/books/move', [BookController::class, 'moveBooks']);
        Route::patch('/books/{book}', [BookController::class, 'update']);
        Route::delete('/books', [BookController::class, 'destroy']);
    });
});
