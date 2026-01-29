import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/book.dart';
import 'seed_categories.dart';

Future<void> seedBooks() async {
  final booksRef = FirebaseFirestore.instance.collection('books');

  final existing = await booksRef.get();
  for (final d in existing.docs) {
    await d.reference.delete();
  }

  final categoryIds = await seedCategories();

  final books = <Book>[
    Book(
      id: '',
      title: 'Fiction Book',
      author: 'Author 1',
      description: '“To the Bright Edge of the World” is a historical novel that follows the journey of a young explorer who travels into the unknown lands of Alaska. Through letters, journals, and reports, the story reveals themes of adventure, discovery, and the clash between civilization and nature. The book explores human curiosity, courage, and the mysteries of the natural world.',
      categoryId: categoryIds['fiction']!,
      rating: 4.5,
      image: 'assets/images/fiction1.jpg',
      isAvailable: true,
      price: 10.0,
    ),
    Book(
      id: '',
      title: 'Mystery Book',
      author: 'Author 2',
      description: '"The Mystery of Darkhill School” is a suspenseful mystery novel about a group of students who uncover strange and frightening secrets at their school. As they investigate unusual events, they face danger, fear, and unexpected twists. The story focuses on friendship, bravery, and solving mysteries hidden in the dark past of Darkhill School.',
      categoryId: categoryIds['mystery']!,
      rating: 4.2,
      image: 'assets/images/mystery1.jpg',
      isAvailable: true,
      price: 15.0,
    ),
    Book(
      id: '',
      title: 'Fantasy Book',
      author: 'Author 3',
      description: '“The Amber Crown” is a fantasy novel set in a magical world where power and destiny are closely connected. The story follows a young hero on a dangerous journey to protect the Amber Crown, a powerful symbol that can change the fate of the kingdom. Along the way, the book explores themes of courage, loyalty, and the fight between good and evil.',
      categoryId: categoryIds['fantasy']!,
      rating: 4.8,
      image: 'assets/images/fantasy1.jpg',
      isAvailable: true,
      price: 12.99,
    ),
    Book(
      id: '',
      title: 'Romance Book',
      author: 'Author 4',
      description: '“Love, Unscripted” is a contemporary romance novel about unexpected love and emotional growth. The story follows two people whose relationship develops naturally, without plans or rules, as they face personal struggles and past experiences. The book explores themes of love, trust, vulnerability, and finding connection in unplanned moments.',
      categoryId: categoryIds['romance']!,
      rating: 4.1,
      image: 'assets/images/romance1.jpg',
      isAvailable: true,
      price: 6.5,
    ),
    Book(
      id: '',
      title: 'Thriller Book',
      author: 'Author 5',
      description: '“The Silent Patient” is a psychological thriller about a woman who stops speaking after being accused of murdering her husband. A determined psychotherapist becomes obsessed with uncovering the truth behind her silence. As the story unfolds, dark secrets and shocking twists reveal the complexity of the human mind and the nature of guilt and trauma.',
      categoryId: categoryIds['thriller']!,
      rating: 4.6,
      image: 'assets/images/thriller1.jpg',
      isAvailable: true,
      price: 8.0,
    ),
    Book(
      id: '',
      title: 'Biography Book',
      author: 'Author 6',
      description: '“The Story of George Washington” is a brief biography that tells the life story of George Washington, the first President of the United States. The book describes his early life, his role in the American Revolutionary War, and his leadership in the founding of the nation. It highlights his honesty, courage, and dedication to freedom, making it an inspiring story for readers of all ages.',
      categoryId: categoryIds['biography']!,
      rating: 4.0,
      image: 'assets/images/biography1.jpg',
      isAvailable: true,
      price: 6.99,
    ),
    Book(
      id: '',
      title: 'History Book',
      author: 'Author 7',
      description: '“The Usborne Book of World History” is an illustrated educational book that introduces readers to major events and civilizations from ancient times to the modern world. It covers important historical periods, cultures, and discoveries in a clear and engaging way. The book is designed to help young readers understand world history through simple explanations and visuals.',
      categoryId: categoryIds['history']!,
      rating: 4.3,
      image: 'assets/images/history1.jpg',
      isAvailable: true,
      price: 3.99,
    ),
  ];

  final batch = FirebaseFirestore.instance.batch();
  for (final b in books) {
    batch.set(booksRef.doc(), b.toMap());
  }
  await batch.commit();
}
