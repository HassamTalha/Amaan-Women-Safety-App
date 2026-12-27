/// Something worth reading. The words here are our own, and the link goes to
/// the people who wrote the article.
class Tip {
  const Tip({
    required this.title,
    required this.summary,
    required this.source,
    required this.link,
    required this.image,
  });

  final String title;
  final String summary;
  final String source;
  final String link;
  final String image;
}

const tips = [
  Tip(
    title: 'Get away first',
    summary: 'Make noise, aim for weak spots and run. The point of self-defence is to escape, not to win.',
    source: 'Healthline',
    link: 'https://www.healthline.com/health/womens-health/self-defense-tips-escape',
    image: 'assets/shake.png',
  ),
  Tip(
    title: 'Know the signs of abuse',
    summary: 'Control over money, phones, clothes or friends is abuse too, even when nobody is hit.',
    source: 'UN Women',
    link: 'https://www.unwomen.org/en/articles/faqs/faqs-signs-of-abuse',
    image: 'assets/contact.png',
  ),
  Tip(
    title: 'Help end violence against girls',
    summary: 'Sixteen things that parents, schools, friends and neighbours can start doing today.',
    source: 'Plan International',
    link: 'https://plan-international.org/case-studies/16-ways-to-end-violence-towards-girls/',
    image: 'assets/information.png',
  ),
];
