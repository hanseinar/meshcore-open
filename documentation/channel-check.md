# Channel check (LA8DKA fork)

Settings → Channel check compares the radio's hashtag channels and the app's channel regions with the rules for a place in Norway, and fixes what you select. It exists to stop local channels from flooding a larger area than they should.

The rules come from [meshcore-no-scopes](https://github.com/hanseinar/meshcore-no-scopes), which follows the MeshNO standard (https://meshno.github.io). The rule file is bundled as `assets/scopes/scopes.json`: one entry per postcode, with the channels the place should have and the region each channel is scoped to. A channel name always has the same region, wherever it is used.

## Use

1. Connect to the radio and wait for the channels to load.
2. Choose the place: **Node position** (the radio's own position), **Postcode**, or **Map**. Node position and Map use the nearest postcode point within 50 km.
3. Check the list. Each channel shows its state:
   - **OK**: on the radio with the right key, and the right region in the app.
   - **Missing**: not on the radio. Neighbour areas are listed but not selected.
   - **Wrong region**: on the radio, but the app has another region or none on it.
   - **Wrong key**: a channel with this name is on the radio with another key.
4. **Fetch regions from repeaters** opens Settings → Regions. A channel whose region is not among the fetched regions is not selected by default, since the repeaters around you may not carry it.
5. **Fix selected** writes missing channels to free slots, rewrites channels with a wrong key, and sets the region on each selected channel. New region names are added to the region list.

Hashtag channels from the rules that are on the radio but not given to the chosen place are checked under **Other channels on the radio**. Channels the rules do not cover (Public, private channels, other hashtags) are listed and left unchanged.

## Limits

- The region of a channel is stored in the app, not on the radio (companion firmware has no per-channel scope). Another app on the same radio does not get these regions.
- The rules cover mainland Norway, with Swedish areas near the border. Svalbard and Jan Mayen are not included.
- Scoped channel sends need companion firmware with flood scope support, and repeaters that carry the regions.
