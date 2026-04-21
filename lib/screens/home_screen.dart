import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/model.dart';
import '../providers/auth_provider.dart';
import '../providers/data_provider.dart';
import '../widgets/game_card.dart';
import 'cart_screen.dart';
import 'game_detail_screen.dart';
import 'library_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _fetch());
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _fetch() async {
    final token = context.read<AuthProvider>().token;
    await context.read<DataProvider>().fetchData(token);
  }

  void _showEpicNotif(GameModel game) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        duration: const Duration(seconds: 3),
        behavior: SnackBarBehavior.floating,
        backgroundColor: const Color(0xFF051937),
        content: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: Image.network(
                game.image,
                width: 52,
                height: 52,
                fit: BoxFit.cover,
                cacheWidth: 104,
                filterQuality: FilterQuality.low,
                errorBuilder: (_, __, ___) => const Icon(Icons.sports_esports),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'SUKSES!',
                    style: TextStyle(
                      color: Color(0xFF00D1FF),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text('${game.title} masuk keranjang.'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _addToCart(GameModel game) {
    final added = context.read<DataProvider>().addToCart(game);
    if (added) {
      _showEpicNotif(game);
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Game sudah ada di keranjang!')),
    );
  }

  void _openCart() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const CartScreen()),
    );
  }

  void _openLibrary() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const LibraryScreen()),
    );
  }

  void _openDetail(GameModel game) {
    Navigator.push(
      context,
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 260),
        pageBuilder: (_, animation, __) {
          return FadeTransition(
            opacity: animation,
            child: GameDetailScreen(
              game: game,
              onAddToCart: () => _addToCart(game),
            ),
          );
        },
      ),
    );
  }

  Widget _buildHeader(AuthProvider auth) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isCompact = constraints.maxWidth < 680;

        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: ConstrainedBox(
            constraints: BoxConstraints(minWidth: constraints.maxWidth),
            child: Row(
              children: [
                const Text(
                  'Enjambre',
                  style: TextStyle(
                    color: Color(0xFF00D1FF),
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(width: 18),
                const Text('Store', style: TextStyle(fontWeight: FontWeight.w700)),
                const SizedBox(width: 12),
                InkWell(
                  onTap: _openLibrary,
                  child: const Padding(
                    padding: EdgeInsets.symmetric(vertical: 6, horizontal: 4),
                    child: Text('Library', style: TextStyle(color: Colors.white70)),
                  ),
                ),
                const SizedBox(width: 12),
                InkWell(
                  onTap: _openCart,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        const Icon(Icons.shopping_cart_outlined),
                        Positioned(
                          right: -8,
                          top: -8,
                          child: Consumer<DataProvider>(
                            builder: (context, data, _) {
                              if (data.cartCount == 0) return const SizedBox.shrink();
                              return Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF00D1FF),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  '${data.cartCount}',
                                  style: const TextStyle(
                                    color: Colors.black,
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                CircleAvatar(
                  radius: 17,
                  backgroundColor: const Color(0xFF2A2E39),
                  child: Text(
                    (auth.displayName.isEmpty ? 'G' : auth.displayName[0]).toUpperCase(),
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  auth.isGuest ? 'Guest Mode' : auth.displayName,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(width: 8),
                if (auth.isGuest)
                  OutlinedButton(
                    onPressed: auth.isLoading
                        ? null
                        : () => context.read<AuthProvider>().loginWithGoogle(),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFF00D1FF),
                      side: const BorderSide(color: Color(0xFF00D1FF)),
                    ),
                    child: Text(isCompact ? 'Login' : 'Login Google'),
                  )
                else
                  TextButton(
                    onPressed: () => context.read<AuthProvider>().switchToGuest(),
                    child: const Text('Guest', style: TextStyle(color: Colors.white70)),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF02205A), Color(0xFF000000)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Container(
                margin: const EdgeInsets.all(16),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: const Color(0x334E5258),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.white10),
                ),
                child: _buildHeader(auth),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: TextField(
                  controller: _searchController,
                  onChanged: (value) => setState(() => _query = value.trim()),
                  decoration: InputDecoration(
                    hintText: 'Search games...',
                    hintStyle: const TextStyle(color: Colors.white54),
                    prefixIcon: const Icon(
                      Icons.search,
                      color: Color(0xFF00D1FF),
                    ),
                    filled: true,
                    fillColor: const Color(0x1AFFFFFF),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(30),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
              const Padding(
                padding: EdgeInsets.fromLTRB(20, 18, 20, 8),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Semua Game',
                    style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800),
                  ),
                ),
              ),
              Expanded(
                child: Consumer<DataProvider>(
                  builder: (context, data, _) {
                    if (data.isLoading) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    if (data.errorMessage != null) {
                      return Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              data.errorMessage!,
                              textAlign: TextAlign.center,
                              style: const TextStyle(color: Colors.redAccent),
                            ),
                            const SizedBox(height: 10),
                            ElevatedButton(onPressed: _fetch, child: const Text('Coba Lagi')),
                          ],
                        ),
                      );
                    }

                    final filtered = data.items.where((game) {
                      if (_query.isEmpty) return true;
                      final q = _query.toLowerCase();
                      return game.title.toLowerCase().contains(q) ||
                          game.genre.toLowerCase().contains(q);
                    }).toList();

                    return GridView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 6, 16, 20),
                      gridDelegate:
                          const SliverGridDelegateWithMaxCrossAxisExtent(
                            maxCrossAxisExtent: 300,
                            mainAxisSpacing: 20,
                            crossAxisSpacing: 20,
                            childAspectRatio: 0.68,
                          ),
                      itemCount: filtered.length,
                      itemBuilder: (context, index) {
                        final game = filtered[index];
                        return GameCard(
                          game: game,
                          onAddToCart: () => _addToCart(game),
                          onOpenDetail: () => _openDetail(game),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
