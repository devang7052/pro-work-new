import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import '../controller/category_detail_controller.dart';
import '../controller/category_detail_state.dart';
import '../widgets/category_worker_card_widget.dart';
import '../../home/screens/widgets/search_home_widget.dart';
import '../../home/controller/home_controller.dart';
import '../widgets/category_load_more_widget.dart';
import '../../../repository/worker/worker_repository_mock.dart';

class CategoryDetailScreen extends StatefulWidget {
  final String categoryName;

  const CategoryDetailScreen({
    super.key,
    required this.categoryName,
  });

  @override
  State<CategoryDetailScreen> createState() => _CategoryDetailScreenState();
}

class _CategoryDetailScreenState extends State<CategoryDetailScreen> {
  late CategoryDetailController _controller;
  late HomeController _homeController;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _controller = CategoryDetailController(
      workerRepository: WorkerRepositoryMock(),
      categoryName: widget.categoryName,
    );
    _homeController = HomeController();
    
    // Initialize the controller
    _controller.initialize();

    // Set up scroll listener for automatic pagination
    _scrollController.addListener(_onScroll);

    // Set system UI overlay style
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    _homeController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    // Auto-load more when reaching near the bottom
    if (_scrollController.position.pixels >= 
        _scrollController.position.maxScrollExtent - 200) {
      _controller.loadMoreWorkers();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        toolbarHeight: 0,
      ),
      body: StreamBuilder<CategoryDetailState>(
        stream: _controller.stateStream,
        initialData: _controller.currentState,
        builder: (context, snapshot) {
          final state = snapshot.data!;
          
          return Column(
            children: [
              // Yellow Header
              _buildYellowHeader(),
              
              // Main Content
              Expanded(
                child: RefreshIndicator(
                  onRefresh: _controller.refreshWorkers,
                  color: const Color(0xFF33816C),
                  child: Padding(
                    padding: EdgeInsets.only(left: 16.w, right: 16.w, top: 20.h),
                    child: Column(
                      children: [
                        // Search bar
                        SearchHomeWidget(
                          controller: _homeController,
                        ),
                        
                        SizedBox(height: 20.h),
                        
                        // Workers list
                        Expanded(
                          child: _buildWorkersList(state),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildYellowHeader() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(16.w, 50.h, 16.w, 14.h),
      decoration: const BoxDecoration(
        color: Color(0xFFFDD835), // Yellow background
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(20),
          bottomRight: Radius.circular(20),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Back button
          GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Row(
                    children: [
                      Transform.rotate(
                        angle: 3.1416/2, // 180 degrees in radians (π)
                        child: Image.asset(
                          'assets/icons/downArrow.png',
                          width: 24.w,
                          height: 24.w,
                          color: const Color(0xFF33816C),
                        ),
                      ),
                      SizedBox(width: 5.w),
                      Text(
                        'Back',
                        style: GoogleFonts.inter(
                          fontSize: 16.sp,
                          color: const Color(0xFF33816C),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
          
          SizedBox(height: 30.h),
          
          // Category title
          Text(
            widget.categoryName,
            style: GoogleFonts.inter(
              fontSize: 24.sp,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF33816C),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWorkersList(CategoryDetailState state) {
    if (state.isLoading && state.workers.isEmpty) {
      return _buildInitialLoadingState();
    }

    if (state.hasError && state.workers.isEmpty) {
      return _buildErrorState(state.errorMessage!);
    }

    if (state.isEmpty) {
      return _buildEmptyState(state.categoryName);
    }

    return ListView.builder(
      controller: _scrollController,
      physics: const AlwaysScrollableScrollPhysics(),
      itemCount: state.workers.length + 1, // +1 for load more widget
      itemBuilder: (context, index) {
        if (index < state.workers.length) {
          return CategoryWorkerCardWidget(
            worker: state.workers[index],
            onTap: () {
            },
          );
        } else {
          // Load more widget
          return CategoryLoadMoreWidget(
            isLoading: state.isLoadingMore,
            hasMore: state.hasMorePages,
            onLoadMore: _controller.loadMoreWorkers,
            currentCount: state.workers.length,
            totalCount: state.totalCount,
          );
        }
      },
    );
  }

  Widget _buildInitialLoadingState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(
            color: Color(0xFF33816C),
          ),
          SizedBox(height: 16.h),
          Text(
            'Loading ${widget.categoryName} services...',
            style: GoogleFonts.inter(
              fontSize: 16.sp,
              fontWeight: FontWeight.w500,
              color: Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(String errorMessage) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.error_outline,
            size: 64.sp,
            color: Colors.red.shade400,
          ),
          SizedBox(height: 16.h),
          Text(
            'Oops! Something went wrong',
            style: GoogleFonts.inter(
              fontSize: 18.sp,
              fontWeight: FontWeight.w600,
              color: Colors.grey.shade800,
            ),
          ),
          SizedBox(height: 8.h),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 32.w),
            child: Text(
              errorMessage,
              style: GoogleFonts.inter(
                fontSize: 14.sp,
                fontWeight: FontWeight.w400,
                color: Colors.grey.shade600,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          SizedBox(height: 24.h),
          ElevatedButton(
            onPressed: _controller.refreshWorkers,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF33816C),
              foregroundColor: Colors.white,
              padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 12.h),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8.r),
              ),
            ),
            child: Text(
              'Try Again',
              style: GoogleFonts.inter(
                fontSize: 14.sp,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(String categoryName) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.search_off,
            size: 64.sp,
            color: Colors.grey.shade400,
          ),
          SizedBox(height: 16.h),
          Text(
            'No $categoryName workers found',
            style: GoogleFonts.inter(
              fontSize: 18.sp,
              fontWeight: FontWeight.w600,
              color: Colors.grey.shade600,
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            'Try adjusting your search terms or check back later',
            style: GoogleFonts.inter(
              fontSize: 14.sp,
              color: Colors.grey.shade500,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 24.h),
          ElevatedButton(
            onPressed: _controller.refreshWorkers,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF33816C),
              foregroundColor: Colors.white,
              padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 12.h),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8.r),
              ),
            ),
            child: Text(
              'Refresh',
              style: GoogleFonts.inter(
                fontSize: 14.sp,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
} 