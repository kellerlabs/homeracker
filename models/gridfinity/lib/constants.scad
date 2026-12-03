// Gridfinity - Bin Base
//
// This file is part of the Gridfinity implementation by KellerLab
// It contains commonly used constants for the Gridfinity system.
//
// MIT License
// Copyright (c) 2025 Patrick Pötz
//
// Permission is hereby granted, free of charge, to any person obtaining a copy
// of this software and associated documentation files (the "Software"), to deal
// in the Software without restriction, including without limitation the rights
// to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
// copies of the Software, and to permit persons to whom the Software is
// furnished to do so, subject to the following conditions:
//
// The above copyright notice and this permission notice shall be included in all
// copies or substantial portions of the Software.
//
// THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
// IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
// FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
// AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
// LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
// OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
// SOFTWARE.

GRIDFINITY_BASE_UNIT = 42;
BINBASE_SUBTRACTOR = 0.5;                                 // Binbase side length is GRIDFINITY_BASE_UNIT * units - BINBASE_SUBTRACTOR
KL_GRIDFINITY_HEIGHT_UNIT = 7;                            // bin heights are multiples of this, bin base included, stacking lip excluded
KL_GRIDFINITY_TOP_EDGE_TRIM = PRINTING_LAYER_HEIGHT * 3;  // baseplate and stacking lip stop this far below their sharp 45 degree top edge, leaving a printable flat top

// Magnet holes, shared by bin base and baseplate so their magnets line up
KL_GRIDFINITY_MAGNET_HOLE_DIAMETER = 6.5;  // fits 6x2mm disc magnets
KL_GRIDFINITY_MAGNET_HOLE_SPACING = 26.2;  // bin base spec: hole centers 4.8mm in from the 35.8mm bottom lip
