abstract final class AppRoutes {
  static const String splash = '/splash';
  static const String welcome = '/welcome';
  static const String login = '/login';
  static const String signup = '/signup';
  static const String assessment = '/assessment';
  static const String home = '/home';
}

abstract final class CareerSkillMap {
  static const Map<String, List<String>> tracks = {
    'Mobile Development': [
      'Flutter',
      'React Native',
      'iOS (Swift)',
      'Android (Kotlin)',
      'Mobile UI/UX',
    ],
    'Web Development': [
      'HTML/CSS',
      'JavaScript',
      'TypeScript',
      'React',
      'Node.js',
      'Next.js',
    ],
    'Data Science & AI': [
      'Python',
      'Machine Learning',
      'Deep Learning',
      'Data Analysis',
      'NLP',
      'Computer Vision',
    ],
    'Backend Engineering': [
      'REST APIs',
      'GraphQL',
      'Databases (SQL)',
      'Databases (NoSQL)',
      'System Design',
      'Cloud (AWS/GCP)',
    ],
    'DevOps & Cloud': [
      'Docker',
      'Kubernetes',
      'CI/CD',
      'Terraform',
      'AWS',
      'GCP',
    ],
    'UI/UX Design': [
      'Figma',
      'User Research',
      'Prototyping',
      'Design Systems',
      'Accessibility',
    ],
    'Cybersecurity': [
      'Network Security',
      'Ethical Hacking',
      'Cryptography',
      'Incident Response',
      'OWASP',
    ],
  };
}
