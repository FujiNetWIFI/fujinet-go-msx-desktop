/*
 * MsxSettingsWindow -- the Settings window: Machine and FujiNet. A toolbar picks
 * the pane, and the window is as tall as it. SettingsWindow.m says when each
 * setting applies.
 *
 * Copyright (C) 2026 Thomas Cherryhomes
 * SPDX-License-Identifier: GPL-3.0-or-later
 */
#pragma once

#import "settings/SettingsPanes.h"

#include "msxsession.h"

@interface MsxSettingsWindow : FujiSettingsPanes
/* machines are the Machine menu's, in its order. */
- (instancetype)initWithSession:(msxsession *)session machines:(NSArray<NSString *> *)machines;
/* The one running, by its place in machines; -1 for none of them. The menu
 * changes it too: the pop-up follows. */
@property (nonatomic) NSInteger machine;
/* One was picked. */
@property (nonatomic, copy) void (^onMachine)(NSInteger picked);
@end
