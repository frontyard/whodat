package qtui

import (
	"os"
	"path/filepath"
	"testing"
)

func TestDMSFilePrefersNewName(t *testing.T) {
	cache := t.TempDir()
	state := t.TempDir()
	t.Setenv("XDG_CACHE_HOME", cache)
	t.Setenv("XDG_STATE_HOME", state)

	// Neither dir → default to the current "dms" name.
	if got, want := dmsColorsPath(), filepath.Join(cache, "dms", "dms-colors.json"); got != want {
		t.Fatalf("default colors path = %q, want %q", got, want)
	}
	if got, want := dmsSessionPath(), filepath.Join(state, "dms", "session.json"); got != want {
		t.Fatalf("default session path = %q, want %q", got, want)
	}

	// Legacy only → fall back to "DankMaterialShell".
	for _, base := range []string{cache, state} {
		if err := os.Mkdir(filepath.Join(base, "DankMaterialShell"), 0o755); err != nil {
			t.Fatal(err)
		}
	}
	if got, want := dmsColorsPath(), filepath.Join(cache, "DankMaterialShell", "dms-colors.json"); got != want {
		t.Fatalf("legacy colors path = %q, want %q", got, want)
	}
	if got, want := dmsSessionPath(), filepath.Join(state, "DankMaterialShell", "session.json"); got != want {
		t.Fatalf("legacy session path = %q, want %q", got, want)
	}

	// Both → prefer "dms".
	for _, base := range []string{cache, state} {
		if err := os.Mkdir(filepath.Join(base, "dms"), 0o755); err != nil {
			t.Fatal(err)
		}
	}
	if got, want := dmsColorsPath(), filepath.Join(cache, "dms", "dms-colors.json"); got != want {
		t.Fatalf("new colors path = %q, want %q", got, want)
	}
	if got, want := dmsSessionPath(), filepath.Join(state, "dms", "session.json"); got != want {
		t.Fatalf("new session path = %q, want %q", got, want)
	}
}

func TestDMSWatchDirs(t *testing.T) {
	cache := t.TempDir()
	state := t.TempDir()
	t.Setenv("XDG_CACHE_HOME", cache)
	t.Setenv("XDG_STATE_HOME", state)

	// Cache: real "dms" + legacy symlink to it (post-rename installs).
	// State: legacy only. The symlinked name must not be reported twice.
	if err := os.Mkdir(filepath.Join(cache, "dms"), 0o755); err != nil {
		t.Fatal(err)
	}
	if err := os.Symlink("dms", filepath.Join(cache, "DankMaterialShell")); err != nil {
		t.Fatal(err)
	}
	if err := os.Mkdir(filepath.Join(state, "DankMaterialShell"), 0o755); err != nil {
		t.Fatal(err)
	}

	got := dmsWatchDirs()
	want := []string{
		filepath.Join(cache, "dms"),
		filepath.Join(state, "DankMaterialShell"),
	}
	if len(got) != len(want) {
		t.Fatalf("dmsWatchDirs = %v, want %v", got, want)
	}
	for i := range want {
		if got[i] != want[i] {
			t.Fatalf("dmsWatchDirs = %v, want %v", got, want)
		}
	}
}
