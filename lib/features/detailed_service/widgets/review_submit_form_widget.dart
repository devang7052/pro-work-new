import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'rating_stars_widget.dart';

class ReviewSubmitFormWidget extends StatefulWidget {
  final Function(int rating, String review) onSubmit;
  final bool isSubmitting;

  const ReviewSubmitFormWidget({
    super.key,
    required this.onSubmit,
    this.isSubmitting = false,
  });

  @override
  State<ReviewSubmitFormWidget> createState() => _ReviewSubmitFormWidgetState();
}

class _ReviewSubmitFormWidgetState extends State<ReviewSubmitFormWidget> {
  int _selectedRating = 0;
  final TextEditingController _reviewController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _reviewController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(6.w),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Title
            Text(
              'Write your review',
              style: GoogleFonts.inter(
                fontSize: 24.sp,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF33816C),
              ),
            ),
            
            SizedBox(height: 16.h),
            
            // Rating stars
            Align(
              alignment: Alignment.centerLeft,
              child: RatingStarsWidget(
                rating: _selectedRating,
                onRatingChanged: (rating) {
                  setState(() {
                    _selectedRating = rating;
                  });
                },
                size: 36,
              ),
            ),
            
            SizedBox(height: 16.h),
            
            // Review text input
            TextFormField(
              controller: _reviewController,
              maxLines: 4,
              maxLength: 500,
              decoration: InputDecoration(
                hintText: 'Write your review',
                hintStyle: GoogleFonts.inter(
                  fontSize: 15.sp,
                  color: Colors.grey.shade400,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.r),
                  borderSide: BorderSide(color: Color(0xFF323232)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.r),
                  borderSide: BorderSide(color: Color(0xFF323232)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.r),
                  borderSide: const BorderSide(color: Color(0xFF33816C), width: 2),
                ),
                contentPadding: EdgeInsets.all(16.w),
                counterStyle: GoogleFonts.inter(
                  fontSize: 12.sp,
                  color: Colors.grey.shade500,
                ),
              ),
              style: GoogleFonts.inter(
                fontSize: 14.sp,
                color: Colors.black87,
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please write a review';
                }
                if (value.trim().length < 10) {
                  return 'Review must be at least 10 characters long';
                }
                return null;
              },
            ),
            
            SizedBox(height: 20.h),
            
            // Submit button
            SizedBox(
              width: double.infinity,
              height: 48.h,
              child: ElevatedButton(
                onPressed: widget.isSubmitting || _selectedRating == 0
                    ? null
                    : _submitReview,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF33816C),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18.r),
                  ),
                  elevation: 0,
                ),
                child: widget.isSubmitting
                    ? SizedBox(
                        width: 20.w,
                        height: 20.w,
                        child: const CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : Text(
                        'Post review',
                        style: GoogleFonts.inter(
                          fontSize: 18.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
              ),
            ),
            
            if (_selectedRating == 0) ...[
              SizedBox(height: 8.h),
              Text(
                'Please select a rating before submitting',
                style: GoogleFonts.inter(
                  fontSize: 12.sp,
                  color: Colors.red.shade600,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ],
        ),
      ),
    );
  }

  void _submitReview() {
    if (_formKey.currentState!.validate() && _selectedRating > 0) {
      widget.onSubmit(_selectedRating, _reviewController.text.trim());
    }
  }
} 