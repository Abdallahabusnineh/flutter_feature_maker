#!/bin/bash
 
echo "🚀 Starting Comprehensive Testing - 20 Test Cases"
echo "=================================================="
echo ""
 
# Clean Template Tests
echo "📦 Testing Clean Template (5 tests)..."
echo -e "Clean\nbloc\nclean_bloc_auth" | feature_maker create
echo -e "Clean\ncubit\nclean_cubit_user" | feature_maker create
echo -e "Clean\nprovider\nclean_provider_profile" | feature_maker create
echo -e "Clean\nriverpod\nclean_riverpod_settings" | feature_maker create
echo -e "Clean\ngetx\nclean_getx_cart" | feature_maker create
 
# MVC Template Tests
echo ""
echo "📦 Testing MVC Template (5 tests)..."
echo -e "MVC\nbloc\nmvc_bloc_product" | feature_maker create
echo -e "MVC\ncubit\nmvc_cubit_order" | feature_maker create
echo -e "MVC\nprovider\nmvc_provider_payment" | feature_maker create
echo -e "MVC\nriverpod\nmvc_riverpod_search" | feature_maker create
echo -e "MVC\ngetx\nmvc_getx_notification" | feature_maker create
 
# MVVM Template Tests
echo ""
echo "📦 Testing MVVM Template (5 tests)..."
echo -e "MVVM\nbloc\nmvvm_bloc_dashboard" | feature_maker create
echo -e "MVVM\ncubit\nmvvm_cubit_analytics" | feature_maker create
echo -e "MVVM\nprovider\nmvvm_provider_report" | feature_maker create
echo -e "MVVM\nriverpod\nmvvm_riverpod_chat" | feature_maker create
echo -e "MVVM\ngetx\nmvvm_getx_message" | feature_maker create
 
# CLEAN_SIMPLE Template Tests
echo ""
echo "📦 Testing CLEAN_SIMPLE Template (5 tests)..."
echo -e "CLEAN_SIMPLE\nbloc\nsimple_bloc_home" | feature_maker create
echo -e "CLEAN_SIMPLE\ncubit\nsimple_cubit_feed" | feature_maker create
echo -e "CLEAN_SIMPLE\nprovider\nsimple_provider_post" | feature_maker create
echo -e "CLEAN_SIMPLE\nriverpod\nsimple_riverpod_comment" | feature_maker create
echo -e "CLEAN_SIMPLE\ngetx\nsimple_getx_like" | feature_maker create
 
echo ""
echo "✅ All 20 tests completed!"
echo "=================================================="