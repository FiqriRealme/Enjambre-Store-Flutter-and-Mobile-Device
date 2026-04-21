import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/model.dart';

class GameDetailScreen extends StatefulWidget {
  const GameDetailScreen({
    super.key,
    required this.game,
    required this.onAddToCart,
  });

  final GameModel game;
  final VoidCallback onAddToCart;

  @override
  State<GameDetailScreen> createState() => _GameDetailScreenState();
}

class _GameDetailScreenState extends State<GameDetailScreen> {
  late int _activeMedia;

  @override
  void initState() {
    super.initState();
    _activeMedia = 0;
  }

  @override
  Widget build(BuildContext context) {
    final media = <String>[
      widget.game.image,
      ...widget.game.gameplayScreenshots,
    ];
    final currency = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'IDR ',
      decimalDigits: 0,
    );

    return Scaffold(
      backgroundColor: const Color(0xFF0C0F1A),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isMobile = constraints.maxWidth < 900;

            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.arrow_back),
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          widget.game.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: isMobile ? 18 : 34,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      if (!isMobile) ...const [
                        SizedBox(width: 12),
                        Text('Overview', style: TextStyle(color: Colors.white)),
                        SizedBox(width: 20),
                        Text('Add-Ons', style: TextStyle(color: Colors.white54)),
                        SizedBox(width: 20),
                        Text('Achievements', style: TextStyle(color: Colors.white54)),
                      ],
                    ],
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    child: isMobile
                        ? Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              _mediaSection(media, 300),
                              const SizedBox(height: 12),
                              _infoPanel(currency),
                            ],
                          )
                        : Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(flex: 7, child: _mediaSection(media, 470)),
                              const SizedBox(width: 22),
                              Expanded(flex: 3, child: _infoPanel(currency)),
                            ],
                          ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _mediaSection(List<String> media, double heroHeight) {
    return Column(
      children: [
        Container(
          height: heroHeight,
          width: double.infinity,
          decoration: BoxDecoration(
            color: Colors.black,
            borderRadius: BorderRadius.circular(12),
          ),
          clipBehavior: Clip.antiAlias,
          child: Image.network(
            media[_activeMedia],
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => const Icon(Icons.image_not_supported),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 74,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemBuilder: (context, index) {
              final isActive = index == _activeMedia;
              return GestureDetector(
                onTap: () => setState(() => _activeMedia = index),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  width: 118,
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: isActive ? const Color(0xFF00D1FF) : Colors.white12,
                    ),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Image.network(media[index], fit: BoxFit.cover),
                ),
              );
            },
            separatorBuilder: (_, __) => const SizedBox(width: 10),
            itemCount: media.length,
          ),
        ),
      ],
    );
  }

  Widget _infoPanel(NumberFormat currency) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF111524),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.game.title,
            style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFF202633),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text('Age ${widget.game.ageRating}'),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  widget.game.violence,
                  style: const TextStyle(color: Colors.white70),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            currency.format(widget.game.price),
            style: const TextStyle(
              fontSize: 28,
              color: Color(0xFF00D1FF),
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: widget.onAddToCart,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF27B9F2),
                foregroundColor: Colors.black,
                minimumSize: const Size(0, 44),
              ),
              child: const Text('Buy Now'),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: widget.onAddToCart,
              child: const Text('Add to Wishlist'),
            ),
          ),
          const Divider(height: 30),
          _metaRow('Metacritic', '${widget.game.metacritic}/100'),
          _metaRow('OpenCritic', '${widget.game.openCritic}/100'),
          _metaRow(
            'Steam Positive',
            '${widget.game.steamPositive}% (${widget.game.steamReviews})',
          ),
          _metaRow('Release Date', widget.game.releaseDate),
          _metaRow('Developer', widget.game.developer),
          _metaRow('Publisher', widget.game.publisher),
          const SizedBox(height: 14),
          Text(
            widget.game.description,
            style: const TextStyle(color: Colors.white70, height: 1.4),
          ),
        ],
      ),
    );
  }

  Widget _metaRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.white54)),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}
