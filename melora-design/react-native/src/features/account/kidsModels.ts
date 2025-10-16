/** A child profile created in Kids Mode (local only). */
export type KidProfile = {
  id: string;
  name: string;
  ageRange: KidAgeRange;
  /** Picked profile photo, if any. */
  photoUri?: string | null;
};

export const KID_AGE_RANGES = ['3–5', '6–8', '9–12'] as const;
export type KidAgeRange = (typeof KID_AGE_RANGES)[number];
