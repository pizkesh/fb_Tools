# Provenance

This repository is an unofficial reconstruction of the release history of
**fb_tools** by Michael Engelke — <https://home.mengelke.de/>. All code is his;
see `LICENSE` (GNU GPL v3).

Nothing here was re-implemented. Every file is the byte-exact content of a
publicly distributed release archive, and every commit carries the release's
own publication date.

## How the history was reconstructed

* **Versions 0.08 – 0.50** were downloaded as single-file gzip archives
  (`fb_tools_NN.php.gz`, `fb_tools_NN.bat.gz`) from `home.mengelke.de`, plus the
  current full package (`fb_tools.7z`) for 0.50. The saved files had placeholder
  names (`_fb_tools_._php(N).gz_`); the real name and source URL were recovered
  from the macOS `com.apple.metadata:kMDItemWhereFroms` extended attribute, which
  is why the mapping above can be stated exactly.
* **Author dates** come from the release date declared inside each file
  (`$ver = "fb_tools 0.49 ... 23.11.2026 by Michael Engelke"`), confirmed
  independently against the project's own release history (`history.txt`, which
  ships in the package, and the *Programmgeschichte* section of the homepage).
  All 84 single-file archives agree on version, date and — for the `.bat`
  variant — the documented byte size, so the version attribution is not a guess.
* **Author vs. committer.** These commit objects were not created by the
  upstream author; the history was reconstructed from published archives.
  Following git's convention for imported history, every commit keeps the two
  roles apart: the *author* is `Michael Engelke <noreply@example.com>` with the release
  date as author date — he wrote this code at that time — while the *committer*
  is the mirror maintainer `pizkesh <gilts.volumes0d@icloud.com>` with the actual
  import time. `git log --committer='pizkesh'` isolates the
  reconstruction; `git log --author='Michael Engelke'` lists the releases.
* **Author address is a placeholder.** The releases only ever credited
  `Michael Engelke <https://mengelke.de/.dg>` — a URL, never an email address,
  so the author email above is not his.
* **Times of day are estimates.** Gzip streams carry no timestamp (`MTIME=0`),
  so only V0.50 has a real time of day (16:23:28, from the archive mtimes and
  the homepage checksum line). Every other author date is 12:00 Europe/Berlin,
  DST-correct.
* Every commit message ends with `Imported-From:` trailers naming the archive(s)
  it was unpacked from.

## Keeping the history current

Releases published after the reconstruction are imported by
`tools/import_release.py`, run daily by `.github/workflows/import-release.yml`.

* **Detection** reads the checksum file <https://home.mengelke.de/fb_tools.md5>
  (the project page on www.mengelke.de carries the same block but answers
  GitHub-hosted runner IPs with HTTP 403):

  ```
  # md5_summer 30.11.2026 16:23:28 (fb_tools 0.50)
  1283156d2c1ec42e8426d9e980f14e5a *fb_tools.bat
  ```

  Numbered URLs can return HTTP 200 with older content. For example, both
  the 51 and 52 URLs served V0.50 while the manifest advertised V0.51.
* **Verification.** Both decompressed files must match the published MD5s.
  If verification fails but both files exactly match the last release commit,
  the job reports `pending`, leaves the repository untouched and retries on
  the next run. Local patches are excluded from this comparison. Mixed or
  unknown downloads fail the job. The same manifest supplies the release
  time, so automated imports use the real time of day rather than the 12:00
  estimate of the reconstructed releases.
* **Workflow.** The job commits on a branch `import/v<version>` and opens a pull
  request. Merge it with **Rebase and merge**: a squash or merge commit would
  replace the commit object and lose the author and the author date.
* **Committer.** Automated imports carry
  `github-actions[bot] <41898282+github-actions[bot]@users.noreply.github.com>`
  as committer instead of `pizkesh`; `git log --author='Michael Engelke'` still
  lists every release either way.
* **Package files.** `fb_tools.7z`, `.txz` and `.deb` live behind a locked
  attachment (`/Projekte/FritzBox;<file>?<token>`) that only serves a browser
  session, so the workflow can only refresh `fb_tools.php` and `fb_tools.bat`.
  Its commits record this in a `Package-Files: not refreshed` trailer. To
  refresh `history.txt`, `fb_config.json`, `libs/` and `plugins/` too, download
  the archive and pass it in:

  ```sh
  python3 tools/import_release.py --package ~/Downloads/fb_tools.7z
  ```

## Known gaps

* Versions **0.00 – 0.07** are documented as internal releases in `history.txt`
  but were never published, so no files exist and no commits were created.
* The gzip downloads contain only `fb_tools.php` and `fb_tools.bat`. The
  package files (`history.txt`, `fb_config.json`, `libs/`, `plugins/`) are
  therefore only present from **0.48** on, where a full package is available
  (0.48 from the saved package, 0.50 from `fb_tools.7z`).
* **V0.49** was distributed as a full package too, but only its `.php`/`.bat`
  were preserved. Its package files are carried over unchanged from 0.48 rather
  than deleted, so the commit shows only what actually changed; the
  `history.txt` visible at that commit is still the 0.48 one.
* Byte sizes recorded per release in `history.txt` refer to `fb_tools.bat`.

## Releases

| Version | Release date | Files in commit | Source |
|---|---|---|---|
| 0.08 | 01.04.2013 | php + bat | `fb_tools_08.php.gz` + `fb_tools_08.bat.gz` (home.mengelke.de) |
| 0.09 | 22.10.2013 | php + bat | `fb_tools_09.php.gz` + `fb_tools_09.bat.gz` (home.mengelke.de) |
| 0.10 | 07.01.2014 | php + bat | `fb_tools_10.php.gz` + `fb_tools_10.bat.gz` (home.mengelke.de) |
| 0.11 | 17.02.2014 | php + bat | `fb_tools_11.php.gz` + `fb_tools_11.bat.gz` (home.mengelke.de) |
| 0.12 | 16.06.2014 | php + bat | `fb_tools_12.php.gz` + `fb_tools_12.bat.gz` (home.mengelke.de) |
| 0.13 | 25.06.2016 | php + bat | `fb_tools_13.php.gz` + `fb_tools_13.bat.gz` (home.mengelke.de) |
| 0.14 | 30.06.2016 | php + bat | `fb_tools_14.php.gz` + `fb_tools_14.bat.gz` (home.mengelke.de) |
| 0.15 | 07.07.2016 | php + bat | `fb_tools_15.php.gz` + `fb_tools_15.bat.gz` (home.mengelke.de) |
| 0.16 | 20.07.2016 | php + bat | `fb_tools_16.php.gz` + `fb_tools_16.bat.gz` (home.mengelke.de) |
| 0.17 | 06.08.2016 | php + bat | `fb_tools_17.php.gz` + `fb_tools_17.bat.gz` (home.mengelke.de) |
| 0.18 | 20.08.2016 | php + bat | `fb_tools_18.php.gz` + `fb_tools_18.bat.gz` (home.mengelke.de) |
| 0.19 | 29.01.2017 | php + bat | `fb_tools_19.php.gz` + `fb_tools_19.bat.gz` (home.mengelke.de) |
| 0.20 | 20.03.2017 | php + bat | `fb_tools_20.php.gz` + `fb_tools_20.bat.gz` (home.mengelke.de) |
| 0.21 | 01.04.2017 | php + bat | `fb_tools_21.php.gz` + `fb_tools_21.bat.gz` (home.mengelke.de) |
| 0.22 | 11.04.2017 | php + bat | `fb_tools_22.php.gz` + `fb_tools_22.bat.gz` (home.mengelke.de) |
| 0.23 | 01.04.2019 | php + bat | `fb_tools_23.php.gz` + `fb_tools_23.bat.gz` (home.mengelke.de) |
| 0.24 | 10.04.2019 | php + bat | `fb_tools_24.php.gz` + `fb_tools_24.bat.gz` (home.mengelke.de) |
| 0.25 | 11.09.2019 | php + bat | `fb_tools_25.php.gz` + `fb_tools_25.bat.gz` (home.mengelke.de) |
| 0.26 | 23.09.2019 | php + bat | `fb_tools_26.php.gz` + `fb_tools_26.bat.gz` (home.mengelke.de) |
| 0.27 | 07.07.2020 | php + bat | `fb_tools_27.php.gz` + `fb_tools_27.bat.gz` (home.mengelke.de) |
| 0.28 | 13.11.2020 | php + bat | `fb_tools_28.php.gz` + `fb_tools_28.bat.gz` (home.mengelke.de) |
| 0.29 | 16.11.2020 | php + bat | `fb_tools_29.php.gz` + `fb_tools_29.bat.gz` (home.mengelke.de) |
| 0.30 | 30.03.2021 | php + bat | `fb_tools_30.php.gz` + `fb_tools_30.bat.gz` (home.mengelke.de) |
| 0.31 | 23.05.2021 | php + bat | `fb_tools_31.php.gz` + `fb_tools_31.bat.gz` (home.mengelke.de) |
| 0.32 | 01.12.2022 | php + bat | `fb_tools_32.php.gz` + `fb_tools_32.bat.gz` (home.mengelke.de) |
| 0.33 | 10.12.2022 | php + bat | `fb_tools_33.php.gz` + `fb_tools_33.bat.gz` (home.mengelke.de) |
| 0.34 | 20.12.2022 | php + bat | `fb_tools_34.php.gz` + `fb_tools_34.bat.gz` (home.mengelke.de) |
| 0.35 | 23.12.2022 | php + bat | `fb_tools_35.php.gz` + `fb_tools_35.bat.gz` (home.mengelke.de) |
| 0.36 | 15.02.2023 | php + bat | `fb_tools_36.php.gz` + `fb_tools_36.bat.gz` (home.mengelke.de) |
| 0.37 | 23.03.2023 | php + bat | `fb_tools_37.php.gz` + `fb_tools_37.bat.gz` (home.mengelke.de) |
| 0.38 | 01.04.2023 | php + bat | `fb_tools_38.php.gz` + `fb_tools_38.bat.gz` (home.mengelke.de) |
| 0.39 | 20.12.2023 | php + bat | `fb_tools_39.php.gz` + `fb_tools_39.bat.gz` (home.mengelke.de) |
| 0.40 | 06.01.2024 | php + bat | `fb_tools_40.php.gz` + `fb_tools_40.bat.gz` (home.mengelke.de) |
| 0.41 | 20.09.2024 | php + bat | `fb_tools_41.php.gz` + `fb_tools_41.bat.gz` (home.mengelke.de) |
| 0.42 | 20.01.2025 | php + bat | `fb_tools_42.php.gz` + `fb_tools_42.bat.gz` (home.mengelke.de) |
| 0.43 | 01.02.2025 | php + bat | `fb_tools_43.php.gz` + `fb_tools_43.bat.gz` (home.mengelke.de) |
| 0.44 | 02.02.2025 | php + bat | `fb_tools_44.php.gz` + `fb_tools_44.bat.gz` (home.mengelke.de) |
| 0.45 | 04.03.2025 | php + bat | `fb_tools_45.php.gz` + `fb_tools_45.bat.gz` (home.mengelke.de) |
| 0.46 | 01.04.2025 | php + bat | `fb_tools_46.php.gz` + `fb_tools_46.bat.gz` (home.mengelke.de) |
| 0.47 | 17.06.2025 | php + bat | `fb_tools_47.php.gz` + `fb_tools_47.bat.gz` (home.mengelke.de) |
| 0.48 | 10.10.2026 | 0.48 package | `fb_tools_48.php.gz` + `fb_tools_48.bat.gz` (home.mengelke.de) |
| 0.49 | 23.11.2026 | php + bat | `fb_tools_49.php.gz` + `fb_tools_49.bat.gz` (home.mengelke.de) |
| 0.50 | 30.11.2026 | 0.50 package | `/Projekte/FritzBox;fb_tools.7z` + `fb_tools.php.gz` (www.mengelke.de) |

## Download archives used

| Placeholder file | Source URL | Bytes | MD5 |
|---|---|---|---|
| `_fb_tools_._php(1).gz_` | https://www.mengelke.de/Projekte/FritzBox;fb_tools.7z?1796479322421b465f8a268cf3dfae2c0e40b9fbcf | 172,632 | `15be8f6255b8e293fc1c17f376d3b654` |
| `_fb_tools_._php(10).gz_` | https://home.mengelke.de/fb_tools_45.bat.gz | 99,121 | `d5af9327fcb92bc29cdb725c6b6e6ca7` |
| `_fb_tools_._php(11).gz_` | https://home.mengelke.de/fb_tools_44.bat.gz | 97,424 | `93dd991adb93425b811b5f867a557a0e` |
| `_fb_tools_._php(12).gz_` | https://home.mengelke.de/fb_tools_46.php.gz | 100,835 | `d07f4144e3bbb45f0ea81c7da0b6d8c4` |
| `_fb_tools_._php(13).gz_` | https://home.mengelke.de/fb_tools_45.php.gz | 98,417 | `432cadbd78260abea6041748c4eed528` |
| `_fb_tools_._php(14).gz_` | https://home.mengelke.de/fb_tools_43.bat.gz | 97,479 | `2273263e79c499697129dcf3b50c9948` |
| `_fb_tools_._php(15).gz_` | https://home.mengelke.de/fb_tools_44.php.gz | 96,707 | `065947468715879f7cef42f96394a7ce` |
| `_fb_tools_._php(16).gz_` | https://home.mengelke.de/fb_tools_42.bat.gz | 96,964 | `5e2b849d29b7012b3c3b483328923e6a` |
| `_fb_tools_._php(17).gz_` | https://home.mengelke.de/fb_tools_41.bat.gz | 94,431 | `f35a51f9b67f389ac65d07c65ed4d9e8` |
| `_fb_tools_._php(18).gz_` | https://home.mengelke.de/fb_tools_43.php.gz | 96,753 | `69a1d75a1c9c841de2f8bb6f29bdc19e` |
| `_fb_tools_._php(19).gz_` | https://home.mengelke.de/fb_tools_42.php.gz | 96,233 | `5dc0d6e51d149f32331d7685385714df` |
| `_fb_tools_._php(2).gz_` | https://home.mengelke.de/fb_tools_49.php.gz | 102,459 | `ea2336c41926372330be1cea6adc3c0a` |
| `_fb_tools_._php(20).gz_` | https://home.mengelke.de/fb_tools_40.bat.gz | 88,239 | `9f4f65e0eee6f2ec54f6ffe479fa2c8a` |
| `_fb_tools_._php(21).gz_` | https://home.mengelke.de/fb_tools_39.bat.gz | 87,877 | `fc7946290b692db0a8d0a3294122a558` |
| `_fb_tools_._php(22).gz_` | https://home.mengelke.de/fb_tools_41.php.gz | 93,723 | `1d5ea332c6505a21e8d73d63aaae6173` |
| `_fb_tools_._php(23).gz_` | https://home.mengelke.de/fb_tools_38.bat.gz | 87,567 | `527137994786ea910964e5e87c33a751` |
| `_fb_tools_._php(24).gz_` | https://home.mengelke.de/fb_tools_40.php.gz | 87,524 | `4daff509c942ca767094ecb2752965b6` |
| `_fb_tools_._php(25).gz_` | https://home.mengelke.de/fb_tools_39.php.gz | 87,165 | `6a8aaa6a30f04b8f41928d249074f403` |
| `_fb_tools_._php(26).gz_` | https://home.mengelke.de/fb_tools_37.bat.gz | 87,472 | `6cfded5d7145643a764735d8286d2fee` |
| `_fb_tools_._php(27).gz_` | https://home.mengelke.de/fb_tools_36.bat.gz | 86,164 | `5649909f916c4066f2e4e4fc77781db9` |
| `_fb_tools_._php(28).gz_` | https://home.mengelke.de/fb_tools_38.php.gz | 86,860 | `2444581caa4ad0ac70b615b11d85f0d5` |
| `_fb_tools_._php(29).gz_` | https://home.mengelke.de/fb_tools_37.php.gz | 86,757 | `82b69ef195b0fbff59f0db4f9a04331a` |
| `_fb_tools_._php(3).gz_` | https://home.mengelke.de/fb_tools_48.bat.gz | 103,216 | `91b65b4e2252c83f2eebeba4d5134484` |
| `_fb_tools_._php(30).gz_` | https://home.mengelke.de/fb_tools_35.bat.gz | 85,455 | `4800f3dd87bef25e3829d6e33535bca2` |
| `_fb_tools_._php(31).gz_` | https://home.mengelke.de/fb_tools_36.php.gz | 85,449 | `f9bcb1cab54adafe3b3f9efef31150d4` |
| `_fb_tools_._php(32).gz_` | https://home.mengelke.de/fb_tools_34.bat.gz | 84,771 | `e5e9a9d16e246282855079424758cbf1` |
| `_fb_tools_._php(33).gz_` | https://home.mengelke.de/fb_tools_35.php.gz | 84,759 | `814547a5c67d066e7b7e0375b07506e8` |
| `_fb_tools_._php(34).gz_` | https://home.mengelke.de/fb_tools_33.bat.gz | 83,922 | `f3c447024477d3f853ba20482c351589` |
| `_fb_tools_._php(35).gz_` | https://home.mengelke.de/fb_tools_32.bat.gz | 83,644 | `955580888c83779edb3564b89dc3dba0` |
| `_fb_tools_._php(36).gz_` | https://home.mengelke.de/fb_tools_34.php.gz | 84,130 | `578eb5a018ddf66025792e54de5df156` |
| `_fb_tools_._php(37).gz_` | https://home.mengelke.de/fb_tools_33.php.gz | 83,267 | `fe8f0da8ff58a254dff2083ab8048ad3` |
| `_fb_tools_._php(38).gz_` | https://home.mengelke.de/fb_tools_31.bat.gz | 66,572 | `009edc6fddb346ec634c4cd077730c32` |
| `_fb_tools_._php(39).gz_` | https://home.mengelke.de/fb_tools_32.php.gz | 82,979 | `91c7c03c873b5fb46f5987f0d2f68b4d` |
| `_fb_tools_._php(4).gz_` | https://www.mengelke.de/Projekte/FritzBox;fb_tools.php.gz?1796479322421b465f8a268cf3dfae2c0e40b9fbcf | 98,695 | `f8e2a96680ee0b4461bbee4dc1b30fb0` |
| `_fb_tools_._php(40).gz_` | https://home.mengelke.de/fb_tools_30.bat.gz | 65,697 | `90702edc35ac692cbd1252c045ebcdbb` |
| `_fb_tools_._php(41).gz_` | https://home.mengelke.de/fb_tools_29.bat.gz | 64,265 | `ab65ef66c47de96be5cf69ae05f14042` |
| `_fb_tools_._php(42).gz_` | https://home.mengelke.de/fb_tools_31.php.gz | 65,976 | `16d5b7dc274202aab2cae9903c0cfca3` |
| `_fb_tools_._php(43).gz_` | https://home.mengelke.de/fb_tools_28.bat.gz | 64,325 | `d271d7c90747541ec68d17c5c4bbbffd` |
| `_fb_tools_._php(44).gz_` | https://home.mengelke.de/fb_tools_30.php.gz | 65,111 | `a56f29a777230bdc4213145c15406414` |
| `_fb_tools_._php(45).gz_` | https://home.mengelke.de/fb_tools_29.php.gz | 63,701 | `196ea5d23fa4befc99a3b6ab53dbf535` |
| `_fb_tools_._php(46).gz_` | https://home.mengelke.de/fb_tools_27.bat.gz | 55,333 | `3d76b1c83285cc515785deca0d875753` |
| `_fb_tools_._php(47).gz_` | https://home.mengelke.de/fb_tools_26.bat.gz | 53,104 | `91c6a493405a700fcc9d5c4b5f68f22a` |
| `_fb_tools_._php(48).gz_` | https://home.mengelke.de/fb_tools_28.php.gz | 63,757 | `b1e5296d2e232bb8a26f7af0598531b6` |
| `_fb_tools_._php(49).gz_` | https://home.mengelke.de/fb_tools_25.bat.gz | 52,578 | `32c515712a04cc875d39089675747861` |
| `_fb_tools_._php(5).gz_` | https://home.mengelke.de/fb_tools_48.php.gz | 102,457 | `8e53ce0507f704250c3cc0be395a55a6` |
| `_fb_tools_._php(50).gz_` | https://home.mengelke.de/fb_tools_27.php.gz | 54,766 | `f2b9b466a0043289708260678bb9bfb2` |
| `_fb_tools_._php(51).gz_` | https://home.mengelke.de/fb_tools_24.bat.gz | 36,890 | `79f1e782bc0d358af57d1ceb133d6a2d` |
| `_fb_tools_._php(52).gz_` | https://home.mengelke.de/fb_tools_26.php.gz | 52,484 | `0f5735536e4c98fbc8cc69c535ebb937` |
| `_fb_tools_._php(53).gz_` | https://home.mengelke.de/fb_tools_23.bat.gz | 36,698 | `55c372a75c211e61240af2167d6fc43c` |
| `_fb_tools_._php(54).gz_` | https://home.mengelke.de/fb_tools_25.php.gz | 52,024 | `701f61e32e1ea1429fc2478fc19a12b3` |
| `_fb_tools_._php(55).gz_` | https://home.mengelke.de/fb_tools_22.bat.gz | 35,067 | `37fa4964550d1b9deaa587d1e7f8767d` |
| `_fb_tools_._php(56).gz_` | https://home.mengelke.de/fb_tools_24.php.gz | 36,403 | `f460ee57c66562c9aa19f46910aa13bd` |
| `_fb_tools_._php(57).gz_` | https://home.mengelke.de/fb_tools_21.bat.gz | 34,509 | `84a97a53b390ac19bd59a0ff5b487f48` |
| `_fb_tools_._php(58).gz_` | https://home.mengelke.de/fb_tools_23.php.gz | 36,195 | `b547968a33e50af20b5b9f18890b290b` |
| `_fb_tools_._php(59).gz_` | https://home.mengelke.de/fb_tools_20.bat.gz | 33,982 | `4b4f211e214ef287fd0210862e7708b0` |
| `_fb_tools_._php(6).gz_` | https://home.mengelke.de/fb_tools_47.bat.gz | 101,746 | `3db6206d6b6973c9c04aa9838987335e` |
| `_fb_tools_._php(60).gz_` | https://home.mengelke.de/fb_tools_22.php.gz | 34,632 | `91c0117b9f1831f596e840aaddeb33cf` |
| `_fb_tools_._php(61).gz_` | https://home.mengelke.de/fb_tools_19.bat.gz | 31,102 | `9f3136d308f26bbcf357469ca9e6b5dd` |
| `_fb_tools_._php(62).gz_` | https://home.mengelke.de/fb_tools_21.php.gz | 34,081 | `150bf39c8c3db2aab0e12a113f2fcbb6` |
| `_fb_tools_._php(63).gz_` | https://home.mengelke.de/fb_tools_18.bat.gz | 29,332 | `e7085869aec060aafc8e20f47d42e18b` |
| `_fb_tools_._php(64).gz_` | https://home.mengelke.de/fb_tools_20.php.gz | 33,564 | `e2c50ca15f08b03a41d91e5fc470e3a8` |
| `_fb_tools_._php(65).gz_` | https://home.mengelke.de/fb_tools_17.bat.gz | 29,122 | `f6cd11cda16451a4e74808ed893ca961` |
| `_fb_tools_._php(66).gz_` | https://home.mengelke.de/fb_tools_19.php.gz | 30,705 | `848eabdc07843a8fdd330ee0f67bec9b` |
| `_fb_tools_._php(67).gz_` | https://home.mengelke.de/fb_tools_16.bat.gz | 27,426 | `e6d735e43c27eaef0e9581e8e2760e46` |
| `_fb_tools_._php(68).gz_` | https://home.mengelke.de/fb_tools_18.php.gz | 28,954 | `69ebb92fa835da9b01e4279fefeb0d4b` |
| `_fb_tools_._php(69).gz_` | https://home.mengelke.de/fb_tools_15.bat.gz | 23,518 | `842e106011f9680dc56cbbc5cc6dc9a8` |
| `_fb_tools_._php(7).gz_` | https://www.mengelke.de/,86o | 17,275,162 | `9d496f67976429b6dc86db0382a9aba0` |
| `_fb_tools_._php(70).gz_` | https://home.mengelke.de/fb_tools_17.php.gz | 28,731 | `85a850af878cdeea91458f62c93bd188` |
| `_fb_tools_._php(71).gz_` | https://home.mengelke.de/fb_tools_14.bat.gz | 20,488 | `f78f21e09296a052cc4fea245eb8cd29` |
| `_fb_tools_._php(72).gz_` | https://home.mengelke.de/fb_tools_16.php.gz | 27,027 | `8b7aaf0e4b81b4d9b8fe5f18a1df13ad` |
| `_fb_tools_._php(73).gz_` | https://home.mengelke.de/fb_tools_15.php.gz | 23,160 | `d14e83fb30f8b0b84c5ff397a9b7dbd6` |
| `_fb_tools_._php(74).gz_` | https://home.mengelke.de/fb_tools_13.bat.gz | 19,900 | `76de0ea9bf30e301822433a1511e1e99` |
| `_fb_tools_._php(75).gz_` | https://home.mengelke.de/fb_tools_12.bat.gz | 8,623 | `1aa33a8f01f03ffc2fa455c0ef484e9e` |
| `_fb_tools_._php(76).gz_` | https://home.mengelke.de/fb_tools_14.php.gz | 20,114 | `7a3c85dd4afd8b68f4c209d69c7ef402` |
| `_fb_tools_._php(77).gz_` | https://home.mengelke.de/fb_tools_11.bat.gz | 8,512 | `fb90a7cd96e4ebc11249a0f039cc59fa` |
| `_fb_tools_._php(78).gz_` | https://home.mengelke.de/fb_tools_13.php.gz | 19,522 | `8c627def222e8e9c03773c8017fcaf0a` |
| `_fb_tools_._php(79).gz_` | https://home.mengelke.de/fb_tools_12.php.gz | 8,347 | `568e782c9f36ff05088fca8701a32242` |
| `_fb_tools_._php(8).gz_` | https://home.mengelke.de/fb_tools_46.bat.gz | 101,606 | `4c232682d9aa4dbb698006143056ef04` |
| `_fb_tools_._php(80).gz_` | https://home.mengelke.de/fb_tools_10.bat.gz | 7,677 | `264bcabae6fbc4a8425f5793623a7426` |
| `_fb_tools_._php(81).gz_` | https://home.mengelke.de/fb_tools_11.php.gz | 8,235 | `4fc2e0e7c6ea3507e6f1572639bb4874` |
| `_fb_tools_._php(82).gz_` | https://home.mengelke.de/fb_tools_09.bat.gz | 5,778 | `27676173c51a7ea98b158ebd033db9c1` |
| `_fb_tools_._php(83).gz_` | https://home.mengelke.de/fb_tools_10.php.gz | 7,380 | `a6c6210f929431e5f31458e91057c8d6` |
| `_fb_tools_._php(84).gz_` | https://home.mengelke.de/fb_tools_09.php.gz | 5,492 | `bfd87479cc4cdc0d547d4a4aadaef244` |
| `_fb_tools_._php(85).gz_` | https://home.mengelke.de/fb_tools_08.bat.gz | 5,722 | `da33aa58c46a6576a18550255794f90f` |
| `_fb_tools_._php(86).gz_` | https://home.mengelke.de/fb_tools_08.php.gz | 5,436 | `fa2e494c56fec457bd5d4014add11290` |
| `_fb_tools_._php(9).gz_` | https://home.mengelke.de/fb_tools_47.php.gz | 100,974 | `c2f9bb44236e6f36dafc4489acff7353` |
| `_fb_tools_._php.gz_` | https://home.mengelke.de/fb_tools_49.bat.gz | 103,224 | `5680beededb07a4228e16ddca35880b2` |

`_fb_tools_._php(7).gz_` is excluded: despite its name it is a portable
PHP-for-Windows ZIP, not an fb_tools release.
