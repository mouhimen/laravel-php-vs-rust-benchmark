<?php

use App\Http\Controllers\BenchmarkController;
use Illuminate\Support\Facades\Route;

Route::get('/hello', [BenchmarkController::class, 'hello']);
Route::get('/posts', [BenchmarkController::class, 'posts']);
Route::get('/compute', [BenchmarkController::class, 'compute']);
