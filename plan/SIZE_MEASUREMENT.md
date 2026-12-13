# How big is the real floor? (measured 2026-12-13 from the phone videos)

## Result used in version 2
- Scale of the floor plan: 0.0135 m per plan pixel (version 1 used 0.011). The floor is about 21.6 m x 14.7 m instead of 17.6 m x 12 m, so every room is about 23 % longer and wider (about 50 % more floor area).
- Ceiling height: 3.5 m (version 1 used 3.0 m).
- Rooftop terrace: about 28 m x 20 m, wrapping around the south and east side of the top floor (version 1 had a 10.5 m x 7.4 m deck).
- Confidence: building scale about +-12 %, ceiling +-0.3 m, rooftop +-25 %. One tape measurement (for example the corridor width or the long outside wall) would fix the scale exactly; the scale is a single number in `project/scripts/plan.gd` (`S`), so it is quick to correct.

## How it was measured
1. Ruler = the height of the phone above the floor. A phone held in front of the chest by an adult is about 1.45 m (+-0.1 m) above the floor.
2. The break room was reconstructed twice from different parts of IMG_9761 (camera positions and 3D points with COLMAP). In both the room measures 4.4 to 4.5 x 2.9 phone-heights, which is about 6.4 m x 4.2 m. In the version 1 plan the same room is 6.1 m x 2.9 m. Long side and short side give 0.0116 and 0.0158 m per pixel; version 2 uses the middle, 0.0135.
3. Ceiling: in the break room the wash basin (rim about 0.85 m) and the ceiling edge are on the same wall; the wall is about 4.3 basin-heights tall, so about 3.5 to 3.7 m.
4. Rooftop: the roof video was filmed mostly while turning on one spot, so there is no usable 3D reconstruction. Distances were estimated per frame from perspective (phone height and how far below the horizon the foot of the parapet appears): the parapet is about 7 to 18 m away in different directions and the terrace continues around the corner of the top floor.
5. The whole-floor reconstruction (640 frames) is too distorted to measure wall-to-wall distances, so the room proportions still come from the fire evacuation plan, as in version 1.

Scripts: `tools/measure2.py`, `tools/roof_rays.py`.
