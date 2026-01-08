class AffirmationTemplate {
  final String text;
  final String category;

  AffirmationTemplate({
    required this.text,
    required this.category,
  });
}

class AffirmationTemplates {
  static List<AffirmationTemplate> getDefaultAffirmations() {
    return [
      // Visionary & Hopeful
      AffirmationTemplate(
        text: 'There are so many good things coming my way.',
        category: 'Visionary',
      ),
      AffirmationTemplate(
        text: 'My future is bright and full of possibilities.',
        category: 'Visionary',
      ),
      AffirmationTemplate(
        text: 'I am creating the life I want, one day at a time.',
        category: 'Visionary',
      ),
      AffirmationTemplate(
        text: 'Amazing opportunities are heading my direction.',
        category: 'Visionary',
      ),
      AffirmationTemplate(
        text: 'The best is yet to come for me and my family.',
        category: 'Visionary',
      ),
      
      // Self-Compassion & Grace
      AffirmationTemplate(
        text: 'I am doing my best, and that is enough.',
        category: 'Self-Compassion',
      ),
      AffirmationTemplate(
        text: 'I don\'t have to do everything perfectly. Progress over perfection.',
        category: 'Self-Compassion',
      ),
      AffirmationTemplate(
        text: 'I am allowed to rest. Taking breaks makes me more productive, not less.',
        category: 'Self-Compassion',
      ),
      AffirmationTemplate(
        text: 'My worth is not measured by my productivity. I am enough just as I am.',
        category: 'Self-Compassion',
      ),
      
      // Capability & Strength
      AffirmationTemplate(
        text: 'I am capable of managing my responsibilities, one task at a time.',
        category: 'Capability',
      ),
      AffirmationTemplate(
        text: 'I can handle today. I don\'t have to solve everything at once.',
        category: 'Capability',
      ),
      AffirmationTemplate(
        text: 'I have overcome challenges before, and I will overcome these too.',
        category: 'Capability',
      ),
      AffirmationTemplate(
        text: 'I am stronger than I think and braver than I know.',
        category: 'Capability',
      ),
      
      // Balance & Boundaries
      AffirmationTemplate(
        text: 'It\'s okay to ask for help. I don\'t have to carry everything alone.',
        category: 'Balance',
      ),
      AffirmationTemplate(
        text: 'I release the need to control everything. Some things can wait.',
        category: 'Balance',
      ),
      AffirmationTemplate(
        text: 'I am worthy of time for myself, not just time for everyone else.',
        category: 'Balance',
      ),
      AffirmationTemplate(
        text: 'Saying no to others sometimes means saying yes to myself.',
        category: 'Balance',
      ),
      
      // Progress & Growth
      AffirmationTemplate(
        text: 'Small steps forward are still progress. I\'m moving in the right direction.',
        category: 'Progress',
      ),
      AffirmationTemplate(
        text: 'Every day I am growing, learning, and becoming more of who I want to be.',
        category: 'Progress',
      ),
      AffirmationTemplate(
        text: 'I celebrate my wins, no matter how small they seem.',
        category: 'Progress',
      ),
    ];
  }
}
