open Lwt
open Cohttp_lwt_unix
open Soup

let extension = ".txt"

let eprintf = Printf.eprintf

let fetch uri =
  let aux =
    Client.get (Uri.of_string uri) >>= fun (_resp, body) ->
    body |> Cohttp_lwt.Body.to_string >|= fun body ->
    eprintf "Body of length: %d\n" (String.length body);
    parse body
  in
  Lwt_main.run aux

type track = {
  num : int;
  title : string;
  has_lyrics : bool;
}

let get_artist body =
  body $ "#name-section span" |> leaf_text |> require

let get_tracks body =
  body $$ "table.track_list tbody tr.track_row_view"

let get_track_info track =
  let num =
    let rel = track |> attribute "rel" |> require in
    Scanf.sscanf rel "tracknum=%d" Fun.id
  in
  let title = track $ "span.track-title" |> leaf_text |> require in
  let has_lyrics = track $ ".info-col a" |> has_attribute "data-lyrics" in
  { num; title; has_lyrics }

let get_lyrics body num =
  let id = "#lyrics_row_" ^ string_of_int num in
  body $ "table.track_list tbody" $ id $ "div" |> leaf_text |> require

let filename_of artist title =
  let pat = Str.regexp ".+ - .+" in
  if Str.string_match pat title 0 then
    title ^ extension
  else
    artist ^ " - " ^ title ^ extension

let save_lyrics artist title lyrics =
  let filename = filename_of artist title in
  eprintf "saving lyrics as %s\n" filename;
  let file = open_out filename in
  output_string file lyrics;
  close_out file

let () =
  if Array.length Sys.argv < 2 then failwith "need url";

  let body = fetch Sys.argv.(1) in

  let artist = get_artist body in
  eprintf "Artist: %s\n" artist;
  eprintf "Album name: %s\n" (body $ ".trackTitle" |> trimmed_texts |> List.hd);

  get_tracks body
  |> iter (fun track ->
      let { num; title; has_lyrics } = get_track_info track in
      eprintf "found %d - %s\n" num title;
      if has_lyrics then begin
        save_lyrics artist title (get_lyrics body num)
      end)
