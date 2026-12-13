# Full source migration (0.3.1)

The current preparation commit is not the import itself. Run the manually dispatched **Import upstream sources (0.3.1)** workflow on main, or use a fresh ordinary clone with Git and Python 3:

```sh
git clone https://github.com/roxas458/OpenMW-Mobile.git
cd OpenMW-Mobile
bash scripts/import_sources.sh
git diff --cached --stat
git commit -m "0.3.1: import complete upstream source snapshots"
git push origin main
```

The script verifies upstream commits, exact tree hashes and blob counts before importing. Git read-tree places source trees in the index without merging upstream commit histories. This preserves all tracked files, file modes, license notices and original author lists. Do not initialize submodules for the migration. It leaves the imported changes staged for review. The workflow performs the same operation on a clean runner, commits using the authorized maintainer's GitHub noreply identity, and pushes normally (no force).

The two source paths remain engine/openmw and platform/android/upstream to minimize build changes. Nested upstream CI files are retained as source, not root workflows. Additional dependencies remain in the pinned source lock and build recipes; they are not all vendored or built.

After import, normal clones contain both complete source snapshots. Build adapters use tracked tree IDs for staging. Native compilation and device tests are separate milestones. GitHub Contributors reflects default-branch history and may take time to update; it does not represent original authorship of imported software.
