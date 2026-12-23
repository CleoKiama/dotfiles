# kanata

After changing any `.kbd` file, regenerate the layer images before reporting done.

- `python3 scripts/generate_images.py` writes every PNG in `docs/images/`.
- The script parses the live config; the `CANONICAL_*` lists are only fallbacks, so check one rendered label against the `.kbd` file before trusting the output.
- `fn.png`, `media.png` and `workspace.png` are leftovers from retired layers unless the generator renders them again.
- Validate the config first: `kanata --check -c config.kbd`.
