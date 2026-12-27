# Skeleton Guren (base body)

Sheet green-screen dari Guren (2026-12-27) dipotong jadi part transparan
di `parts/`, dirangkai pose idle/run (`pose_idle.png`, `pose_run.png`),
preview + GIF di `previews/skeleton-guren/`. Pivot di `pivot.json`.

Part Godot 512x640 di `godot/` terdaftar sebagai skin `skeleton_guren`
di `data/skins.json` (bisa `HumanSkeleton.load_skin("skeleton_guren")`),
tetapi **bukan skin default gameplay**: belum berkostum dan run depan
terbaca shuffle. Telinga elf tidak dipakai Heri. Cacat lengkap di
`pivot.json` bagian `defects`.
