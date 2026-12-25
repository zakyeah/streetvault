<?php

namespace Database\Seeders;

use App\Models\User;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\Hash;

class AdminUserSeeder extends Seeder
{
    public function run(): void
    {
        User::updateOrCreate(
            ['email' => 'admin@streetvault.test'],
            [
                'name'     => 'STREETVAULT Admin',
                'password' => Hash::make('Admin123!'),
                'role'     => 'admin',
                'phone'    => '0800000000',
            ]
        );

        User::updateOrCreate(
            ['email' => 'customer@streetvault.test'],
            [
                'name'     => 'Demo Customer',
                'password' => Hash::make('Customer123!'),
                'role'     => 'customer',
                'phone'    => '0811111111',
            ]
        );
    }
}