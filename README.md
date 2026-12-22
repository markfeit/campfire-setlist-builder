# Automatic Setlist Builder for Campfire

The `Makefile` in this directory scans the contents of a
[Campfire](https://campfire-songbook.com/) repository and generates
setlists:

 * **All-Songs Setlists** - Two setlists consisting of all songs in
     the repository, one in alphabetical order and another sorted with
     the most-recently-modified songs first.

* **Tag Setlists** - One setlist for each tag identified in all of the
    songs containing all songs having that tag.  Tags are identified
    using the [Chordpro `tag`
    directive](https://www.chordpro.org/chordpro/directives-tag/)
    only; the `{meta: tag ...}` format is not currently recognized
    since Campfire writes `{tag: ...}` directives.


## Prerequisites and Installation

The following are required:

 * A system with the standard POSIX utilities (Linux and macOS work
   fine).
 * GNU Make

To install, simply clone this repository.


## Customization

To customize the Makefile's behavior, copy `Makefile.local-sample` to
`Makefile.local`, and edit the contents.  Documentation is inside.


## Execution

Run `make install` to generate the setlists and install the into the
Campfire repository.

Other useful `make` targets:

 * `uninstall` - Remove the generated playlists from the repository.
 * `clean` - Remove all build by-products.
