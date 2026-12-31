<?php

namespace App\Services;

use GdImage;
use Illuminate\Contracts\Filesystem\Filesystem;
use Illuminate\Http\UploadedFile;
use Illuminate\Support\Facades\Storage;
use Illuminate\Support\Str;
use Illuminate\Validation\ValidationException;
use Symfony\Component\HttpFoundation\StreamedResponse;

class PhotoStorage
{
    public static function rules(): array
    {
        return ['required', 'file', 'image', 'mimes:jpg,jpeg,png,webp',
            'max:'.config('pawmate.photos.max_kb'),
            'dimensions:min_width=200,min_height=200,max_width=6000,max_height=6000'];
    }

    /** Re-encodes as JPEG, which drops EXIF data such as GPS coordinates. */
    public function store(UploadedFile $file, string $dir, int $maxSide = 1600): string
    {
        $image = @imagecreatefromstring($file->get());
        if (! $image) {
            throw ValidationException::withMessages(['photo' => "We couldn't read that image."]);
        }
        $image = $this->orient($image, $file);

        $scale = min(1, $maxSide / max(imagesx($image), imagesy($image)));
        $w = max(1, (int) round(imagesx($image) * $scale));
        $h = max(1, (int) round(imagesy($image) * $scale));
        $out = imagecreatetruecolor($w, $h);
        imagefill($out, 0, 0, imagecolorallocate($out, 255, 255, 255));
        imagecopyresampled($out, $image, 0, 0, 0, 0, $w, $h, imagesx($image), imagesy($image));

        ob_start();
        imagejpeg($out, null, 82);
        $bytes = ob_get_clean();

        $path = trim($dir, '/').'/'.Str::uuid().'.jpg';
        if (! $this->disk()->put($path, $bytes, 'private')) {
            throw new \RuntimeException('Could not store photo.');
        }

        return $path;
    }

    public function delete(?string ...$paths): void
    {
        $paths = array_values(array_filter($paths));
        if ($paths) {
            $this->disk()->delete($paths);
        }
    }

    public function response(?string $path, string $cache = 'private, max-age=86400'): StreamedResponse
    {
        abort_unless($path && $this->disk()->exists($path), 404);

        return $this->disk()->response($path, null, [
            'Content-Type' => 'image/jpeg',
            'Cache-Control' => $cache,
            'X-Content-Type-Options' => 'nosniff',
        ]);
    }

    private function orient(GdImage $image, UploadedFile $file): GdImage
    {
        if ($file->getMimeType() !== 'image/jpeg' || ! function_exists('exif_read_data')) {
            return $image;
        }
        $angle = match ((@exif_read_data($file->getRealPath()) ?: [])['Orientation'] ?? 1) {
            3 => 180, 6 => -90, 8 => 90, default => 0,
        };

        return $angle ? imagerotate($image, $angle, 0) : $image;
    }

    private function disk(): Filesystem
    {
        return Storage::disk(config('pawmate.photos.disk'));
    }
}
