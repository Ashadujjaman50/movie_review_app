import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_colors.dart';
import '../../core/app_strings.dart';
import '../../domain/entities/movie.dart';
import '../provider/movie_provider.dart';

class DetailsScreen extends StatefulWidget {
  const DetailsScreen({super.key, required this.movie});
  final Movie movie;

  @override
  State<DetailsScreen> createState() => _DetailsScreenState();
}

class _DetailsScreenState extends State<DetailsScreen> {
  Map<String, dynamic>? movieDetails;
  bool isLoading = true;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _fetchMovieDetails();
  }

  void _fetchMovieDetails() async {
    try {
      final details = await Provider.of<MovieProvider>(
        context,
        listen: false,
      ).fetchMovieDetails(widget.movie.id);
      if (mounted) {
        setState(() {
          movieDetails = details;
          isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error fetching movie details: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF02171E), // Dark background color
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeaderCard(context),
                  const SizedBox(height: 16),
                  _buildActionButtons(),
                  const SizedBox(height: 24),
                  _buildDescription(),
                  const SizedBox(height: 40),
                ],
              ),
            ),
    );
  }

  Widget _buildHeaderCard(BuildContext context) {
    final movie = widget.movie;
    final runtime = movieDetails?['runtime'] as int?;
    final runtimeStr = runtime != null
        ? '${runtime ~/ 60} hr ${runtime % 60} min'
        : 'N/A';
    final releaseDate = movieDetails?['release_date'] ?? movie.releaseDate;

    // Try to get production company name
    final List? companies = movieDetails?['production_companies'];
    final bool hasCompanies = companies?.isNotEmpty ?? false;

    final production = hasCompanies
        ? companies![0]['name'] ?? 'Production N/A'
        : 'Production N/A';

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 40, 16, 16),
      decoration: BoxDecoration(
        color: const Color(0xFF152F3A).withOpacity(0.6),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: Colors.white10, width: 0.5),
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Column(
            children: [
              // Backdrop Image
              ClipRRect(
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(30),
                  topRight: Radius.circular(30),
                ),
                child: Stack(
                  children: [
                    CachedNetworkImage(
                      imageUrl:
                          '${AppStrings.imageBaseUrl}${movie.backdropPath ?? movie.posterPath}',
                      height: 240,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    ),
                    Positioned.fill(
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.transparent,
                              const Color(0xFF152F3A).withOpacity(0.9),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              // Content Info Section
              Padding(
                padding: const EdgeInsets.only(
                  left: 145,
                  top: 12,
                  right: 16,
                  bottom: 12,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      movie.title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _buildSmallIconText(
                      Icons.calendar_view_day_outlined,
                      'Directed by Alfonso Cuarón',
                    ),
                    const SizedBox(height: 6),
                    _buildSmallIconText(Icons.person_outline, production),
                  ],
                ),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: Divider(color: Colors.white12, height: 1),
              ),
              // Bottom row with stats
              Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: 20,
                  horizontal: 16,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildStatItem(Icons.access_time, runtimeStr),
                    _buildStatItem(Icons.calendar_month_outlined, releaseDate),
                    _buildStatItem(
                      Icons.remove_red_eye_outlined,
                      'Not Watched',
                    ),
                  ],
                ),
              ),
            ],
          ),
          // Poster Overlay
          Positioned(
            top: 90,
            left: 20,
            child: Container(
              height: 180,
              width: 115,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.5),
                    blurRadius: 15,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: CachedNetworkImage(
                  imageUrl: '${AppStrings.imageBaseUrl}${movie.posterPath}',
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),
          // Back Button
          Positioned(
            top: 20,
            left: 20,
            child: GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.black26,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white10),
                ),
                child: const Icon(
                  Icons.arrow_back,
                  color: Colors.white,
                  size: 24,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSmallIconText(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, color: Colors.white54, size: 14),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(color: Colors.white54, fontSize: 11),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget _buildStatItem(IconData icon, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: Colors.white70, size: 18),
        const SizedBox(width: 8),
        Text(text, style: const TextStyle(color: Colors.white70, fontSize: 13)),
      ],
    );
  }

  Widget _buildActionButtons() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        children: [
          Expanded(
            child: _buildActionButton(
              icon: Icons.play_arrow_rounded,
              label: 'Watch Trailer',
              backgroundColor: const Color(0xFF344F59),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _buildActionButton(
              icon: Icons.bookmark_add_outlined,
              label: 'Add to Wishlist',
              backgroundColor: const Color(0xFF344F59),
            ),
          ),
          const SizedBox(width: 8),
          _buildActionButton(
            icon: Icons.add,
            label: 'Log',
            backgroundColor: const Color(0xFFFFB800),
            textColor: Colors.white,
            isCompact: true,
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required Color backgroundColor,
    Color textColor = Colors.white,
    bool isCompact = false,
  }) {
    return Container(
      padding: EdgeInsets.symmetric(
        vertical: 12,
        horizontal: isCompact ? 12 : 6,
      ),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(25),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: textColor, size: 18),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              label,
              style: TextStyle(
                color: textColor,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDescription() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Text(
        widget.movie.overview,
        style: TextStyle(
          color: Colors.white.withOpacity(0.85),
          fontSize: 16,
          height: 1.6,
          fontWeight: FontWeight.w400,
        ),
        textAlign: TextAlign.justify,
      ),
    );
  }
}
