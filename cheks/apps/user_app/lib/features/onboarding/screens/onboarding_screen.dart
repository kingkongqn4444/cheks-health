import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:cheks_ui/cheks_ui.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _controller = PageController();
  int _currentPage = 0;

  static const _pages = [
    _OnboardingPage(
      icon: Icons.monitor_heart_outlined,
      title: 'Theo dõi sức khỏe nhanh chóng',
      description: 'Ghi nhận và phân tích các chỉ số sức khỏe mỗi ngày',
    ),
    _OnboardingPage(
      icon: Icons.family_restroom,
      title: 'Bảo vệ sức khỏe cho cả gia đình',
      description: 'Quản lý hồ sơ sức khỏe cho bạn và người thân',
    ),
    _OnboardingPage(
      icon: Icons.science_outlined,
      title: 'Dịch vụ xét nghiệm uy tín',
      description: 'Đặt lịch xét nghiệm tại nhà, nhanh chóng và tiện lợi',
    ),
    _OnboardingPage(
      icon: Icons.shield_outlined,
      title: 'Bảo mật thông tin sức khỏe',
      description: 'Dữ liệu được mã hóa và bảo vệ theo tiêu chuẩn',
    ),
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Skip button
            Align(
              alignment: Alignment.topRight,
              child: TextButton(
                onPressed: () => context.go('/login'),
                child: const Text('Bỏ qua'),
              ),
            ),
            // Pages
            Expanded(
              child: PageView.builder(
                controller: _controller,
                onPageChanged: (i) => setState(() => _currentPage = i),
                itemCount: _pages.length,
                itemBuilder: (_, i) => _buildPage(_pages[i]),
              ),
            ),
            // Dots indicator
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(_pages.length, (i) => _buildDot(i)),
            ),
            const SizedBox(height: 32),
            // Action button
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: CheksButton(
                label: _currentPage == _pages.length - 1
                    ? 'Bắt đầu'
                    : 'Tiếp tục',
                onPressed: () {
                  if (_currentPage == _pages.length - 1) {
                    context.go('/login');
                  } else {
                    _controller.nextPage(
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeInOut,
                    );
                  }
                },
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildPage(_OnboardingPage page) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 40),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(page.icon, size: 100, color: CheksColors.primary),
          const SizedBox(height: 40),
          Text(
            page.title,
            style: Theme.of(context).textTheme.headlineMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          Text(
            page.description,
            style: Theme.of(context).textTheme.bodyLarge,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildDot(int index) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      margin: const EdgeInsets.symmetric(horizontal: 4),
      height: 8,
      width: _currentPage == index ? 24 : 8,
      decoration: BoxDecoration(
        color: _currentPage == index
            ? CheksColors.primary
            : CheksColors.border,
        borderRadius: BorderRadius.circular(4),
      ),
    );
  }
}

class _OnboardingPage {
  final IconData icon;
  final String title;
  final String description;

  const _OnboardingPage({
    required this.icon,
    required this.title,
    required this.description,
  });
}
