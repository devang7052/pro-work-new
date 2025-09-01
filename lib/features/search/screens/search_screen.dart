import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:proworkandroidapp/models/worker_model/worker_model.dart';
import '../controller/search_controllers.dart';
import '../../../models/worker_search/worker_search_response_model.dart';
import '../widgets/search_header_widget.dart';
import '../../category_detail/widgets/category_worker_card_widget.dart';

class SearchScreen extends StatefulWidget {
  final String? initialQuery;

  const SearchScreen({super.key, this.initialQuery});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  late SearchControllers _searchController;
  final TextEditingController _textController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _searchController = SearchControllers();
    
    if (widget.initialQuery != null) {
      _textController.text = widget.initialQuery!;
      _searchController.searchWorkers(widget.initialQuery!);
    }
    
    _scrollController.addListener(_onScroll);
    
    // Automatically focus the text field when the screen opens
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _focusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    _textController.dispose();
    _scrollController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >= 
        _scrollController.position.maxScrollExtent - 200) {
      _searchController.loadMoreResults();
    }
  }

  void _onSearchChanged(String query) {
    _searchController.searchWorkersWithDelay(query);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Search Workers',
          style: TextStyle(
            color: Colors.black,
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: Column(
        children: [
          // Search Header
          SearchHeaderWidget(
            controller: _textController,
            focusNode: _focusNode,
            onChanged: _onSearchChanged,
            onClear: () {
              _textController.clear();
              _searchController.clearSearch();
            },
          ),
          
          // Search Results
          Expanded(
            child: StreamBuilder<SearchState>(
              stream: _searchController.searchStateStream,
              builder: (context, snapshot) {
                final state = snapshot.data ?? SearchState.initial();
                
                if (state.isLoading && state.workers.isEmpty) {
                  return _buildLoadingState();
                }
                
                if (state.hasError && state.workers.isEmpty) {
                  return _buildErrorState(state.errorMessage);
                }
                
                if (state.workers.isEmpty && !state.isLoading) {
                  return _buildEmptyState();
                }
                
                return _buildResultsList(state);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingState() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(Colors.green),
          ),
          SizedBox(height: 16),
          Text(
            'Searching workers...',
            style: TextStyle(
              color: Colors.grey,
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(String? message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.error_outline,
            size: 64,
            color: Colors.grey,
          ),
          const SizedBox(height: 16),
          Text(
            message ?? 'Something went wrong',
            style: const TextStyle(
              color: Colors.grey,
              fontSize: 16,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () {
              if (_textController.text.isNotEmpty) {
                _searchController.searchWorkers(_textController.text);
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              foregroundColor: Colors.white,
            ),
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            _textController.text.isEmpty 
              ? ''
              : 'No workers found',
            style: TextStyle(
              color: Color(0xFF33816C),
              fontWeight: FontWeight.w300,
              fontSize: 16,
            ),
            textAlign: TextAlign.center,
          ),
          if (_textController.text.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              'Try different keywords',
              style: TextStyle(
                color: Colors.grey[500],
                fontSize: 14,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildResultsList(SearchState state) {
    return Column(
      children: [
        // Results header
        if (state.workers.isNotEmpty)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                if (state.currentPage > 1) ...[
                  Text(
                    ' (Page ${state.currentPage})',
                    style: TextStyle(
                      color: Colors.grey[500],
                      fontSize: 12,
                    ),
                  ),
                ],
              ],
            ),
          ),
        
        // Workers list
        Expanded(
          child: ListView.builder(
            controller: _scrollController,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: state.workers.length + (state.hasMore ? 1 : 0),
            itemBuilder: (context, index) {
              if (index == state.workers.length) {
                return _buildLoadMoreIndicator(state.isLoadingMore);
              }
              
              return CategoryWorkerCardWidget(
                worker: state.workers[index],
                onTap: () => _onWorkerTap(state.workers[index]),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildLoadMoreIndicator(bool isLoadingMore) {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Center(
        child: isLoadingMore
          ? const CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(Colors.green),
            )
          : const Text(
              'Scroll to load more',
              style: TextStyle(
                color: Colors.grey,
                fontSize: 14,
              ),
            ),
      ),
    );
  }

  void _onWorkerTap(WorkerModel worker) {
    // TODO: Navigate to worker detail screen
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Selected: ${worker.shopName}'),
        backgroundColor: Colors.green,
      ),
    );
  }
} 