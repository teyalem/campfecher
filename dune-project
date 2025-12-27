(lang dune 3.20)

(name campfetcher)

(generate_opam_files true)

(source
 (github username/reponame))

(authors "Hyeonung Baek <wiserlix@gmail.com>")

(maintainers "<maintainer@example.com>")

(license LICENSE)

(documentation https://url/to/documentation)

(package
 (name campfetcher)
 (synopsis "Bandcamp lyrics fetcher")
 (description "Bandcamp lyrics fetcher")
 (depends
   ocaml
   cohttp-lwt-unix
   lambdasoup)
 (tags
  ("lyrics" "bandcamp")))

; See the complete stanza docs at https://dune.readthedocs.io/en/stable/reference/dune-project/index.html
