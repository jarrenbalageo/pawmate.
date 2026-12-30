<?php

namespace Tests\Feature;

use App\Models\User;
use Illuminate\Database\QueryException;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;
use Tests\TestCase;

class SchemaConstraintsTest extends TestCase
{
    use RefreshDatabase;

    private function insert(string $table, array $row): string
    {
        $id = (string) Str::uuid();
        DB::table($table)->insert(['id' => $id] + $row);

        return $id;
    }

    private function assertRejected(callable $write): void
    {
        try {
            DB::transaction($write);
            $this->fail('Expected the database to reject this write.');
        } catch (QueryException) {
            $this->addToAssertionCount(1);
        }
    }

    public function test_matching_constraints(): void
    {
        $user = User::factory()->create();
        $pets = [$this->insert('pets', ['owner_id' => $user->id, 'name' => 'A']), $this->insert('pets', ['owner_id' => $user->id, 'name' => 'B'])];
        sort($pets);
        [$a, $b] = $pets;

        $match = ['pet_a_id' => $a, 'pet_b_id' => $b, 'mode' => 'playdate'];
        $this->insert('matches', $match);
        $this->assertRejected(fn () => $this->insert('matches', $match));
        $this->assertRejected(fn () => $this->insert('matches', ['pet_a_id' => $b, 'pet_b_id' => $a, 'mode' => 'companion']));
        $this->insert('matches', ['mode' => 'companion'] + $match);

        $swipe = ['user_id' => $user->id, 'pet_id' => $a, 'target_pet_id' => $b, 'mode' => 'playdate', 'action' => 'like'];
        $this->insert('swipes', $swipe);
        $this->assertRejected(fn () => $this->insert('swipes', $swipe));

        $this->assertRejected(fn () => $this->insert('blocks', ['blocker_id' => $user->id, 'blocked_id' => $user->id]));
        $this->assertRejected(fn () => $this->insert('veterinary_verifications', ['pet_id' => $a, 'status' => 'verified']));
    }

    public function test_audit_logs_are_append_only(): void
    {
        DB::table('audit_logs')->insert(['action' => 'test']);
        $this->assertRejected(fn () => DB::table('audit_logs')->update(['action' => 'changed']));
        $this->assertRejected(fn () => DB::table('audit_logs')->delete());
    }
}
