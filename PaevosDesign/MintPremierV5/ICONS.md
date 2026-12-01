# Icons

All icons are drawn on a 24 x 24 grid, no fill, stroke 1.6 (tab bar and header icons use stroke 1.8), round caps and joins. Row glyphs render at 17 pt inside a 36 pt circle. SVG path data below can be pasted into `Path` or an asset catalog.

| Name | Used for | SVG |
|---|---|---|
| cart | Groceries | `<path d="M3 4h2l2.4 11h10.2l2-8H6.2"/><circle cx="9" cy="19" r="1.3"/><circle cx="17" cy="19" r="1.3"/>` |
| fork | Dining | `<path d="M7 3v7a2 2 0 0 0 4 0V3M9 3v18M17 3c-2.2 1.6-3 4.4-2.6 8H17v10"/>` |
| cup | Coffee (not used on these screens) | `<path d="M5 8h11v6a4 4 0 0 1-4 4H9a4 4 0 0 1-4-4z"/><path d="M16 10h2a2 2 0 0 1 0 4h-2"/>` |
| bus | Transport | `<rect x="4" y="4" width="16" height="13" rx="3"/><path d="M4 11h16M8 20v-3M16 20v-3"/>` |
| bag | Shopping | `<path d="M5 8h14l-1 12H6z"/><path d="M9 8a3 3 0 0 1 6 0"/>` |
| shield | Insurance | `<path d="M12 3l7 3v5c0 5-3 8-7 10-4-2-7-5-7-10V6z"/>` |
| phone | Phone bill | `<rect x="7" y="3" width="10" height="18" rx="2.5"/><path d="M11 18h2"/>` |
| note | Subscriptions | `<path d="M5 4h14v16l-3-2-2 2-2-2-2 2-2-2-3 2z"/><path d="M9 9h6M9 13h4"/>` |
| bank | Income | `<path d="M3 10l9-6 9 6M5 10v8M10 10v8M14 10v8M19 10v8M3 20h18"/>` |
| cal | Rent | `<rect x="4" y="5" width="16" height="15" rx="3"/><path d="M4 10h16M9 3v4M15 3v4"/>` |
| menu | Header menu button | `<path d="M5 8h14M9 16h10"/>` |
| back | Back button | `<path d="M15 5l-7 7 7 7"/>` |
| home (tab) | Home tab | `<path d="M4 11l8-7 8 7v8a1 1 0 0 1-1 1h-4v-6H9v6H5a1 1 0 0 1-1-1z"/>` |
| activity (tab) | Activity tab | `<path d="M4 7h16M4 12h16M4 17h10"/>` |
| goals (tab) | Goals tab | `<path d="M12 3a9 9 0 1 0 0 18 9 9 0 0 0 0-18zM12 8a4 4 0 1 0 0 8 4 4 0 0 0 0-8z"/>` |
| search | Search field | `<circle cx="11" cy="11" r="6.5"/><path d="M16 16l4 4"/>` |
| coin (brand, Ask tab) | Logo and Ask tab | two ellipses: `<ellipse cx="12" cy="9" rx="7" ry="3.2" fill="#C9A25D"/><ellipse cx="12" cy="14" rx="7" ry="3.2" fill="#53C6A2"/>` |

## Added in v4

Same rules as above: viewBox 0 0 24 24, fill none, stroke currentColor, stroke width 1.6 (2 for the check mark on the category picker), round caps and joins. Sizes: row glyph 17 pt inside a 36 pt hairline circle; banner and empty-state glyphs 20 pt.

| Name | Used on | Paths |
|---|---|---|
| bell | Settings, Alerts | `<path d="M6 16V11a6 6 0 0 1 12 0v5l1.5 2h-15z"></path><path d="M10 20a2 2 0 0 0 4 0"></path>` |
| lock | Settings, Empty state | `<rect x="5" y="11" width="14" height="9" rx="2.5"></rect><path d="M8 11V8a4 4 0 0 1 8 0v3"></path>` |
| user | Settings profile | `<circle cx="12" cy="8.5" r="3.5"></circle><path d="M5 20c.8-3.6 3.6-5.5 7-5.5s6.2 1.9 7 5.5"></path>` |
| help | Settings | `<circle cx="12" cy="12" r="8.5"></circle><path d="M9.8 9.6a2.3 2.3 0 0 1 4.4.8c0 1.6-2.2 1.9-2.2 3.3"></path><path d="M12 16.8v.1"></path>` |
| out | Settings, Sign out | `<path d="M10 4H6a2 2 0 0 0-2 2v12a2 2 0 0 0 2 2h4"></path><path d="M15 8l4 4-4 4M19 12H9"></path>` |
| target | Settings, Budgets | `<circle cx="12" cy="12" r="8.5"></circle><circle cx="12" cy="12" r="4.5"></circle><circle cx="12" cy="12" r="1"></circle>` |
| card | Bills, Accounts | `<rect x="3" y="6" width="18" height="12" rx="3"></rect><path d="M3 10.5h18M7 15h3"></path>` |
| plus | Goals, Accounts add rows | `<path d="M12 5v14M5 12h14"></path>` |
| trash | Privacy | `<path d="M5 7h14M10 7V5h4v2M7 7l1 12h8l1-12"></path>` |
| export | Privacy | `<path d="M12 15V4M8 8l4-4 4 4"></path><path d="M5 14v5h14v-5"></path>` |
| wifi | Offline banner | `<path d="M3 9a14 14 0 0 1 18 0M6 12.5a9.5 9.5 0 0 1 12 0M9 16a5 5 0 0 1 6 0"></path><path d="M12 19.5v.1"></path>` |
| chat | Ask rows, Settings | `<path d="M5 6h14a2 2 0 0 1 2 2v7a2 2 0 0 1-2 2h-6l-4 3v-3H5a2 2 0 0 1-2-2V8a2 2 0 0 1 2-2z"></path>` |
| eye | Empty state | `<path d="M2.5 12S6 5.5 12 5.5 21.5 12 21.5 12 18 18.5 12 18.5 2.5 12 2.5 12z"></path><circle cx="12" cy="12" r="2.8"></circle>` |
| check | Category picker | `<path d="M5 12.5l4.5 4.5L19 7.5"></path>` |
