import 'package:flutter/material.dart';
import 'package:lekra/services/theme.dart';

class AppReviewsSection extends StatelessWidget {
  const AppReviewsSection({super.key});

  static const List<_DemoReview> reviews = [
    _DemoReview(
      name: 'Priya Sharma',
      initials: 'PS',
      rating: 5,
      review:
          'Great shopping experience! The app is easy to use and finding my favourite products is very simple.',
    ),
    _DemoReview(
      name: 'Rahul Patil',
      initials: 'RP',
      rating: 5,
      review:
          'Nice collection of products and a smooth checkout experience. Really convenient!',
    ),
    _DemoReview(
      name: 'Sneha Kulkarni',
      initials: 'SK',
      rating: 4,
      review:
          'I like the simple design and product variety. Looking forward to more offers.',
    ),
    _DemoReview(
      name: 'Amit Deshmukh',
      initials: 'AD',
      rating: 5,
      review:
          'Easy to explore products and the overall shopping experience is very good.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 28),

        // Section Header
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Customer Reviews',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'What customers say about our app',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.grey.shade600,
                        ),
                  ),
                ],
              ),
            ),
            // Container(
            //   padding: const EdgeInsets.symmetric(
            //     horizontal: 9,
            //     vertical: 5,
            //   ),
            //   decoration: BoxDecoration(
            //     color: primaryColor.withOpacity(0.10),
            //     borderRadius: BorderRadius.circular(20),
            //   ),
            //   child: Text(
            //     'DEMO',
            //     style: TextStyle(
            //       color: primaryColor,
            //       fontSize: 10,
            //       fontWeight: FontWeight.bold,
            //       letterSpacing: 0.8,
            //     ),
            //   ),
            // ),
          ],
        ),

        const SizedBox(height: 16),

        // Horizontal Review List
        SizedBox(
          height: 195,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            itemCount: reviews.length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              final review = reviews[index];

              return _ReviewCard(review: review);
            },
          ),
        ),

        const SizedBox(height: 12),

        // Center(
        //   child: Text(
        //     'Sample customer reviews',
        //     style: TextStyle(
        //       color: Colors.grey.shade500,
        //       fontSize: 11,
        //     ),
        //   ),
        // ),
      ],
    );
  }
}

class _ReviewCard extends StatelessWidget {
  final _DemoReview review;

  const _ReviewCard({required this.review});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 275,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.grey.shade200,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.035),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 21,
                backgroundColor: primaryColor.withOpacity(0.12),
                child: Text(
                  review.initials,
                  style: TextStyle(
                    color: primaryColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  review.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                    color: Colors.black87,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // Star Rating
          Row(
            children: [
              ...List.generate(
                5,
                (index) => Icon(
                  index < review.rating
                      ? Icons.star_rounded
                      : Icons.star_outline_rounded,
                  size: 17,
                  color: Colors.amber.shade700,
                ),
              ),
              const SizedBox(width: 5),
              Text(
                '${review.rating}.0',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),

          Expanded(
            child: Text(
              review.review,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12,
                height: 1.5,
                color: Colors.grey.shade700,
              ),
            ),
          ),

          const Divider(height: 14),

          Row(
            children: [
              Icon(
                Icons.chat_bubble_outline_rounded,
                size: 13,
                color: Colors.grey.shade500,
              ),
              const SizedBox(width: 5),
              Text(
                'Customer feedback',
                style: TextStyle(
                  fontSize: 10,
                  color: Colors.grey.shade500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DemoReview {
  final String name;
  final String initials;
  final int rating;
  final String review;

  const _DemoReview({
    required this.name,
    required this.initials,
    required this.rating,
    required this.review,
  });
}
