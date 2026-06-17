// SVG asset constants (logo, alffa mark)
// Logo and decorative SVG colors are artistic -- exempt from CSS var extraction.
// These are fixed design elements, not thematic UI colors.

// Logo SVG v3 (Wheeler U-loop + mass gap turnstile, refined geometry)
export const LOGO_SVG = '<svg viewBox="0 0 81 117" width="66" height="95" fill="none" style="flex-shrink:0;overflow:visible">'
// Left vertical + right vertical
+ '<path d="M10 17V79" stroke="currentColor" stroke-width="7" stroke-linecap="square"/>'
+ '<path d="M71 21V79" stroke="currentColor" stroke-width="7" stroke-linecap="square"/>'
// Turnstile bars
+ '<path d="M10 49H30" stroke="currentColor" stroke-width="7" stroke-linecap="square"/>'
+ '<path d="M51 49H71" stroke="currentColor" stroke-width="7" stroke-linecap="square"/>'
// Filled dot (bit) and hollow dot (it)
+ '<path d="M10 20C15.5228 20 20 15.5228 20 10C20 4.47715 15.5228 0 10 0C4.47715 0 0 4.47715 0 10C0 15.5228 4.47715 20 10 20Z" fill="currentColor"/>'
+ '<path d="M71 1.25C75.8325 1.25 79.75 5.16751 79.75 10C79.75 14.8325 75.8325 18.75 71 18.75C66.1675 18.75 62.25 14.8325 62.25 10C62.25 5.16751 66.1675 1.25 71 1.25Z" stroke="currentColor" stroke-width="2.5"/>'
// 4-pointed star sparks in turnstile gap (hidden, animated by JS)
+ '<g id="logo-sparks" style="opacity:0">'
+ '<path d="M37 49C37 47.5 38 46 38 46C38 46 39 47.5 39 49C39 50.5 38 52 38 52C38 52 37 50.5 37 49Z" fill="#FF4444" class="logo-spark" style="transform-origin:38px 49px"/>'
+ '<path d="M40 47C40 45.8 41 44.5 41 44.5C41 44.5 42 45.8 42 47C42 48.2 41 49.5 41 49.5C41 49.5 40 48.2 40 47Z" fill="#FFCC00" class="logo-spark" style="transform-origin:41px 47px"/>'
+ '<path d="M43 49.5C43 48 44 46.5 44 46.5C44 46.5 45 48 45 49.5C45 51 44 52.5 44 52.5C44 52.5 43 51 43 49.5Z" fill="#3399FF" class="logo-spark" style="transform-origin:44px 49.5px"/>'
+ '<path d="M40 51C40 50 41 48.5 41 48.5C41 48.5 42 50 42 51C42 52 41 53.5 41 53.5C41 53.5 40 52 40 51Z" fill="#22DD77" class="logo-spark" style="transform-origin:41px 51px"/>'
+ '</g>'
// Striated rainbow arch — 6 concentric arcs
+ '<path d="M7 82C7 91.0174 10.5295 99.6654 16.8119 106.042C23.0944 112.418 31.6152 116 40.5 116C49.3848 116 57.9056 112.418 64.1881 106.042C70.4705 99.6654 74 91.0174 74 82" stroke="#FF4444" stroke-width="1.8"/>'
+ '<path d="M8 82C8 90.7521 11.4241 99.1458 17.519 105.335C23.614 111.523 31.8805 115 40.5 115C49.1195 115 57.386 111.523 63.481 105.335C69.5759 99.1458 73 90.7521 73 82" stroke="#FF8822" stroke-width="1.8"/>'
+ '<path d="M9 82C9 90.4869 12.3187 98.6263 18.2261 104.627C24.1335 110.629 32.1457 114 40.5 114C48.8543 114 56.8665 110.629 62.7739 104.627C68.6813 98.6263 72 90.4869 72 82" stroke="#FFCC00" stroke-width="1.8"/>'
+ '<path d="M10 82C10 90.2217 13.2134 98.1067 18.9332 103.92C24.6531 109.734 32.4109 113 40.5 113C48.5891 113 56.3469 109.734 62.0668 103.92C67.7866 98.1067 71 90.2217 71 82" stroke="#22DD77" stroke-width="1.8"/>'
+ '<path d="M11 82C11 89.9565 14.108 97.5871 19.6404 103.213C25.1727 108.839 32.6761 112 40.5 112C48.3239 112 55.8273 108.839 61.3596 103.213C66.892 97.5871 70 89.9565 70 82" stroke="#3399FF" stroke-width="1.8"/>'
+ '<path d="M12 82C12 89.6913 15.0027 97.0675 20.3475 102.506C25.6922 107.945 32.9413 111 40.5 111C48.0587 111 55.3078 107.945 60.6525 102.506C65.9973 97.0675 69 89.6913 69 82" stroke="#AA55FF" stroke-width="1.8"/>'
+ '</svg>';

// Alffa text mark
export const ALFFA_SVG = '<svg viewBox="45 -8 230 72" height="14" style="opacity:0.55"><g fill="none" stroke="#c45" stroke-linecap="round" stroke-linejoin="round"><g transform="translate(11,0)"><path d="M 80 24 C 74 14, 55 15, 55 30 C 55 44, 68 49, 79 42 C 87 37, 84 27, 80 24" stroke-width="5"/><path d="M 82 14 C 81 26, 79 38, 85 54" stroke-width="5"/><path d="M 101 2 C 98 14, 100 34, 104 54" stroke-width="5"/><path d="M 134 -2 C 126 -5, 115 3, 118 17 C 120 31, 122 43, 124 56" stroke-width="5"/><path d="M 108 24 C 117 20, 130 21, 138 26" stroke-width="4.5"/><path d="M 166 1 C 158 -3, 147 5, 149 19 C 151 33, 153 44, 155 56" stroke-width="5"/><path d="M 141 26 C 150 22, 162 23, 170 28" stroke-width="4.5"/><path d="M 204 26 C 198 16, 179 17, 178 32 C 177 45, 189 51, 202 44 C 209 40, 207 30, 204 26" stroke-width="5"/><path d="M 206 16 C 205 28, 203 40, 208 55" stroke-width="5"/></g></svg>';

// Aware Sun avatar — cute sun-computer-brain mark for the "The Aware Sun" paper promo
export const AWARE_SUN_AVATAR = '<svg viewBox="0 0 48 48" width="18" height="18" style="flex-shrink:0;vertical-align:middle"><defs><radialGradient id="asAvatarGrad" cx="42%" cy="38%" r="62%"><stop offset="0%" stop-color="#ffe08a"/><stop offset="60%" stop-color="#f0a833"/><stop offset="100%" stop-color="#d9731a"/></radialGradient></defs><g stroke="#f0a833" stroke-width="2.6" stroke-linecap="round"><line x1="24" y1="9" x2="24" y2="3.5"/><line x1="24" y1="39" x2="24" y2="44.5"/><line x1="9" y1="24" x2="3.5" y2="24"/><line x1="39" y1="24" x2="44.5" y2="24"/><line x1="34.6" y1="13.4" x2="38.5" y2="9.5"/><line x1="13.4" y1="13.4" x2="9.5" y2="9.5"/><line x1="34.6" y1="34.6" x2="38.5" y2="38.5"/><line x1="13.4" y1="34.6" x2="9.5" y2="38.5"/></g><g fill="#5a554e"><rect x="16.5" y="34" width="3" height="9" rx="1.2"/><rect x="22.5" y="35" width="3" height="9" rx="1.2"/><rect x="28.5" y="34" width="3" height="9" rx="1.2"/></g><circle cx="24" cy="24" r="14.5" fill="url(#asAvatarGrad)"/><g fill="none" stroke="#2f8fbf" stroke-width="1.5" stroke-linecap="round"><path d="M14.5 19 Q18.5 14.5 23 17.8"/><path d="M25 17.8 Q29.5 14.5 33.5 19"/></g><g fill="#2f8fbf"><circle cx="14.5" cy="19" r="1.4"/><circle cx="24" cy="17.4" r="1.4"/><circle cx="33.5" cy="19" r="1.4"/></g><circle cx="18.6" cy="26.4" r="2.5" fill="#fff"/><circle cx="29.4" cy="26.4" r="2.5" fill="#fff"/><circle cx="19.1" cy="26.7" r="1.25" fill="#3a2410"/><circle cx="29.9" cy="26.7" r="1.25" fill="#3a2410"/><circle cx="14.4" cy="29.6" r="1.9" fill="#ff9a8a" opacity="0.65"/><circle cx="33.6" cy="29.6" r="1.9" fill="#ff9a8a" opacity="0.65"/><path d="M19.5 31.2 Q24 35.4 28.5 31.2" fill="none" stroke="#7a3a12" stroke-width="1.9" stroke-linecap="round"/></svg>';
