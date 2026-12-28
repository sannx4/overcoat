# Third-party code and assets

This is the OVERCOAT web application, not a redistributed standalone component collection. The component registry implementations below are integrated into this application.

| Library | Used in application | Source |
|---|---|---|
| React Bits | BlurText hero title, adapted wrapper to span for heading semantics | https://reactbits.dev/r/BlurText-JS-CSS.json |
| Watermelon UI | Badge secondary registry example adapted to state status; official base badge implementation | https://ui.watermelon.sh/r/badge-2.json and https://ui.watermelon.sh/r/badge.json |
| Kokonut UI | CommandButton with working R keyboard shortcut to reset the lab | https://kokonutui.com/r/command-button.json |
| Apache ECharts | Real sampled gesture displacement by time | https://echarts.apache.org/ |
| Anime.js | Hero entrance animation, disabled when reduced motion is preferred | https://animejs.com/ |
| Three.js | Original procedural 3D preview | https://threejs.org/ |

React Bits is MIT + Commons Clause (see public/licenses/react-bits.txt). Its code may be used in an application, not redistributed or sold as a standalone component collection.
Kokonut UI is MIT (public/licenses/kokonut-ui.txt). Watermelon UI publishes its open-source components through its registry; the underlying badge is the shadcn-style primitive. Watermelon component URLs identify the source rather than implying ownership. See public/licenses and each installed dependency for applicable licenses. The npm lockfile pins dependencies.
The arena cover is a captured still of this project's own procedural Three.js scene. No external music or copyrighted game assets were added. The legacy demo is the previously created OVERCOAT browser experiment, included separately without claiming new native functionality.
