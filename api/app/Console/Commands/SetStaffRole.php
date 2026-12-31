<?php

namespace App\Console\Commands;

use App\Models\User;
use App\Support\Audit;
use Illuminate\Console\Command;
use Illuminate\Support\Str;

class SetStaffRole extends Command
{
    protected $signature = 'staff:role {email} {role : owner, moderator, reviewer, or admin}';

    protected $description = 'Change an existing account’s role';

    public function handle(): int
    {
        $role = $this->argument('role');
        $user = User::where('email', Str::lower($this->argument('email')))->first();
        if (! $user || ! in_array($role, ['owner', ...array_keys(User::PERMISSIONS)], true)) {
            $this->error($user ? 'Unknown role.' : 'Account not found.');

            return self::FAILURE;
        }

        Audit::log(null, 'staff.role_changed', 'user', $user->id, null, ['from' => $user->role, 'to' => $role]);
        $user->forceFill(['role' => $role])->save();
        $this->info("{$user->email} is now {$role}.");

        return self::SUCCESS;
    }
}
