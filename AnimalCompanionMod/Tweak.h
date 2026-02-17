#pragma once
#include <substrate.h>
#include <UIKit/UIKit.h>
#include <objc/runtime.h>
#include <dlfcn.h>
#include <mach/mach.h>

// ─── Memory Helpers ───────────────────────────────────────────────────────────
static uintptr_t GetBaseAddress() {
    return (uintptr_t)dlopen(NULL, RTLD_NOW);
}

static void WriteFloat(uintptr_t addr, float val) {
    kern_return_t kr = vm_protect(mach_task_self(), addr, sizeof(float), false,
                                   VM_PROT_READ | VM_PROT_WRITE | VM_PROT_COPY);
    if (kr == KERN_SUCCESS) *(float*)addr = val;
}

static void WriteInt(uintptr_t addr, int val) {
    kern_return_t kr = vm_protect(mach_task_self(), addr, sizeof(int), false,
                                   VM_PROT_READ | VM_PROT_WRITE | VM_PROT_COPY);
    if (kr == KERN_SUCCESS) *(int*)addr = val;
}

// ─── Monster List ─────────────────────────────────────────────────────────────
static NSArray<NSString *> *ACMonsterNames() {
    return @[
        @"Bark Lurker",   @"Frostpaw",    @"Mudcrawler",
        @"Gloomfly",      @"Stoneback",   @"Emberwolf",
        @"Craghopper",    @"Thornmane",   @"Swampjaw",
        @"Driftfang",     @"Ashclaw",     @"Veilstalker",
        @"Cinderpup",     @"Bogsnapper",  @"Ironhide",
    ];
}
