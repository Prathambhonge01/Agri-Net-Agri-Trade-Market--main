import 'package:flutter/material.dart';
import '../../config/color_constants.dart';

class TrainingVideosScreen extends StatefulWidget {
  const TrainingVideosScreen({super.key});

  @override
  State<TrainingVideosScreen> createState() => _TrainingVideosScreenState();
}

class _TrainingVideosScreenState extends State<TrainingVideosScreen> {
  final List<VideoCategory> _categories = [
    VideoCategory(name: 'All', icon: Icons.video_library),
    VideoCategory(name: 'Cultivation', icon: Icons.agriculture),
    VideoCategory(name: 'Pest Control', icon: Icons.bug_report),
    VideoCategory(name: 'Irrigation', icon: Icons.water_drop),
    VideoCategory(name: 'Harvesting', icon: Icons.cut),
    VideoCategory(name: 'Marketing', icon: Icons.store),
  ];

  final List<Video> _videos = [
    Video(
      id: 'V001',
      title: 'Modern Wheat Cultivation Techniques',
      category: 'Cultivation',
      duration: '15:30',
      views: '12.5K',
      thumbnail: '',
      isNew: true,
      isTrending: true,
    ),
    Video(
      id: 'V002',
      title: 'Organic Pest Control Methods',
      category: 'Pest Control',
      duration: '22:15',
      views: '8.2K',
      thumbnail: '',
      isNew: false,
      isTrending: true,
    ),
    Video(
      id: 'V003',
      title: 'Drip Irrigation Setup Guide',
      category: 'Irrigation',
      duration: '18:45',
      views: '5.1K',
      thumbnail: '',
      isNew: true,
      isTrending: false,
    ),
    Video(
      id: 'V004',
      title: 'Combine Harvester Operation',
      category: 'Harvesting',
      duration: '25:00',
      views: '15.3K',
      thumbnail: '',
      isNew: false,
      isTrending: true,
    ),
    Video(
      id: 'V005',
      title: 'How to Get Best Price for Your Crop',
      category: 'Marketing',
      duration: '12:20',
      views: '20.1K',
      thumbnail: '',
      isNew: false,
      isTrending: false,
    ),
    Video(
      id: 'V006',
      title: 'Soil Health Management',
      category: 'Cultivation',
      duration: '19:10',
      views: '9.8K',
      thumbnail: '',
      isNew: true,
      isTrending: true,
    ),
  ];

  String _selectedCategory = 'All';

  @override
  Widget build(BuildContext context) {
    final filteredVideos = _selectedCategory == 'All'
        ? _videos
        : _videos.where((v) => v.category == _selectedCategory).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Training Videos'),
        backgroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {},
          ),
          IconButton(
            icon: const Icon(Icons.download),
            onPressed: () {},
          ),
        ],
      ),
      body: Column(
        children: [
          // Categories
          Container(
            height: 50,
            margin: const EdgeInsets.symmetric(vertical: 16),
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _categories.length,
              itemBuilder: (context, index) {
                final category = _categories[index];
                final isSelected = _selectedCategory == category.name;
                return Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: FilterChip(
                    avatar: Icon(
                      category.icon,
                      size: 18,
                      color: isSelected ? Colors.white : AppColors.primary,
                    ),
                    label: Text(category.name),
                    selected: isSelected,
                    onSelected: (selected) {
                      setState(() {
                        _selectedCategory = category.name;
                      });
                    },
                    selectedColor: AppColors.primary,
                    labelStyle: TextStyle(
                      color: isSelected ? Colors.white : Colors.black87,
                    ),
                  ),
                );
              },
            ),
          ),
          
          // Featured Section
          Container(
            height: 220,
            margin: const EdgeInsets.only(bottom: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: Text(
                    'Featured Videos',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: _videos.where((v) => v.isTrending).take(5).length,
                    itemBuilder: (context, index) {
                      final video = _videos.where((v) => v.isTrending).toList()[index];
                      return _buildFeaturedCard(video);
                    },
                  ),
                ),
              ],
            ),
          ),
          
          // All Videos Section
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'All Videos',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      TextButton(
                        onPressed: () {},
                        child: const Text('View All'),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: filteredVideos.length,
                    itemBuilder: (context, index) {
                      return _buildVideoCard(filteredVideos[index]);
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeaturedCard(Video video) {
    return Container(
      width: 280,
      margin: const EdgeInsets.only(right: 12),
      child: Card(
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                Container(
                  height: 140,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                  ),
                  child: Center(
                    child: Icon(Icons.play_circle_filled, size: 50, color: AppColors.primary),
                  ),
                ),
                if (video.isNew)
                  Positioned(
                    top: 8,
                    right: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: const Text(
                        'NEW',
                        style: TextStyle(color: Colors.white, fontSize: 10),
                      ),
                    ),
                  ),
                Positioned(
                  bottom: 8,
                  right: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.black54,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      video.duration,
                      style: const TextStyle(color: Colors.white, fontSize: 10),
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    video.title,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.play_arrow, size: 14, color: Colors.grey),
                      const SizedBox(width: 4),
                      Text(
                        '${video.views} views',
                        style: const TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVideoCard(Video video) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Container(
          width: 100,
          height: 70,
          decoration: BoxDecoration(
            color: Colors.grey.shade300,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              const Icon(Icons.play_circle_filled, color: Colors.white70),
              Positioned(
                bottom: 4,
                right: 4,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                  color: Colors.black54,
                  child: Text(
                    video.duration,
                    style: const TextStyle(color: Colors.white, fontSize: 10),
                  ),
                ),
              ),
            ],
          ),
        ),
        title: Text(
          video.title,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              video.category,
              style: const TextStyle(fontSize: 12, color: AppColors.primary),
            ),
            const SizedBox(height: 4),
            Text(
              '${video.views} views',
              style: const TextStyle(fontSize: 11, color: Colors.grey),
            ),
          ],
        ),
        trailing: video.isNew
            ? Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: const Text(
                  'NEW',
                  style: TextStyle(color: Colors.white, fontSize: 10),
                ),
              )
            : null,
        onTap: () {
          _showVideoPlayer(video);
        },
      ),
    );
  }

  void _showVideoPlayer(Video video) {
    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          child: Container(
            width: MediaQuery.of(context).size.width * 0.9,
            height: MediaQuery.of(context).size.height * 0.5,
            color: Colors.black,
            child: Column(
              children: [
                AppBar(
                  title: Text(video.title),
                  backgroundColor: Colors.black,
                  automaticallyImplyLeading: false,
                  actions: [
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
                Expanded(
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.play_circle_filled,
                          size: 80,
                          color: Colors.white.withOpacity(0.8),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Video Player Demo',
                          style: TextStyle(color: Colors.white.withOpacity(0.6)),
                        ),
                        Text(
                          'Duration: ${video.duration}',
                          style: TextStyle(color: Colors.white.withOpacity(0.4), fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class VideoCategory {
  final String name;
  final IconData icon;

  VideoCategory({required this.name, required this.icon});
}

class Video {
  final String id;
  final String title;
  final String category;
  final String duration;
  final String views;
  final String thumbnail;
  final bool isNew;
  final bool isTrending;

  Video({
    required this.id,
    required this.title,
    required this.category,
    required this.duration,
    required this.views,
    required this.thumbnail,
    required this.isNew,
    required this.isTrending,
  });
}