# Orix Sign

Mobile-first iOS IPA preparation and signing workspace.

## Current preview
- Responsive Safari-friendly interface.
- Select an IPA package and inspect its filename and size.
- Select a personal signing certificate (.p12/.pfx) and provisioning profile.
- Files remain in the browser page; this preview does not upload certificate material.
- Recommended Apps includes ZeroXR.

## Important status
This is a frontend preview, not a working IPA signer. It does not generate certificates, modify an IPA, perform Apple code signing, or install apps. A production signer needs a secure signing service that validates authorized signing identities and provisioning profiles, handles entitlements correctly, signs all required code bundles, and returns a signed IPA. Never expose private signing keys or certificate passwords in client-side code.

## Preview
Open `index.html` in a browser or serve this folder as a static site.
