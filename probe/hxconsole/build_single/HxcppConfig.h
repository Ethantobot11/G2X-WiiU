#ifndef HXCPP_CONFIG_INCLUDED
#define HXCPP_CONFIG_INCLUDED

#if !defined(__WIIU__) && !defined(NO___WIIU__)
#define __WIIU__ 
#endif

#if !defined(__WUT__) && !defined(NO___WUT__)
#define __WUT__ 
#endif

#if !defined(__CAFE__) && !defined(NO___CAFE__)
#define __CAFE__ 
#endif

#if !defined(HAXEWIIU) && !defined(NO_HAXEWIIU)
#define HAXEWIIU 
#endif

#if !defined(HXCPP_BIG_ENDIAN) && !defined(NO_HXCPP_BIG_ENDIAN)
#define HXCPP_BIG_ENDIAN 
#endif

#if !defined(HXCPP_WIIU_CONSOLE) && !defined(NO_HXCPP_WIIU_CONSOLE)
#define HXCPP_WIIU_CONSOLE 
#endif

#if !defined(HXCPP_VISIT_ALLOCS) && !defined(NO_HXCPP_VISIT_ALLOCS)
#define HXCPP_VISIT_ALLOCS 
#endif

#if !defined(HXCPP_STACK_TRACE) && !defined(NO_HXCPP_STACK_TRACE)
#define HXCPP_STACK_TRACE 
#endif

#if !defined(HXCPP_STACK_LINE) && !defined(NO_HXCPP_STACK_LINE)
#define HXCPP_STACK_LINE 
#endif

#if !defined(HXCPP_SINGLE_THREADED_APP) && !defined(NO_HXCPP_SINGLE_THREADED_APP)
#define HXCPP_SINGLE_THREADED_APP 
#endif

#if !defined(HX_SMART_STRINGS) && !defined(NO_HX_SMART_STRINGS)
#define HX_SMART_STRINGS 
#endif

#if !defined(HXCPP_API_LEVEL) && !defined(NO_HXCPP_API_LEVEL)
#define HXCPP_API_LEVEL 430
#endif

#include <hxcpp.h>

#endif
