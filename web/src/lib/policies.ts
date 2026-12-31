export const policies = {
  privacy: {
    title: "Privacy notice",
    sections: [
      ["Approximate location", "Other owners see a general area or approximate distance. Your exact home location stays private."],
      ["Private health documents", "Uploaded health documents are private by default. Only you and authorized reviewers can open them."],
      ["Your consent", "We ask for your consent before processing personal data and your pet’s health records."],
      ["Control over your data", "You’ll be able to access, correct, and delete your account data."],
    ],
  },
  terms: {
    title: "Terms of use",
    sections: [
      ["Your account", "Keep your login details private and give accurate information about yourself and your pets."],
      ["No animal sales", "Selling animals, auctions, and unmoderated commercial breeding aren’t allowed."],
      ["Your decisions", "You’re responsible for decisions about your pets and for following local laws."],
    ],
  },
  community: {
    title: "Community rules",
    sections: [
      ["Honest profiles", "Share accurate information and only claim verification that has been completed."],
      ["Respect other owners", "Harassment, spam, and pressure to breed or meet aren’t allowed."],
      ["Stay safe", "You can report, block, or unmatch anyone. Moderators review reports and may restrict accounts."],
    ],
  },
  welfare: {
    title: "Animal welfare principles",
    sections: [
      ["Welfare comes first", "Safety and eligibility checks run before any profile is ranked."],
      ["Talk to a veterinarian", "A match is an introduction. Consult a qualified veterinarian and follow local laws before any breeding decision."],
      ["No guarantees", "We don’t provide veterinary advice, genetic counselling, fertility assessment, or any guarantee of healthy offspring."],
      ["Supervised introductions", "Arrange a supervised introduction and watch how both animals respond."],
      ["Report concerns", "Report suspected animal abuse so it can be escalated promptly."],
    ],
  },
} as const;

export type PolicyId = keyof typeof policies;
