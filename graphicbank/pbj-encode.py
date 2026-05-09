#!/usr/bin/env python3
# Encode PBJ,
# Copyright (C) 2015  Johnathan Roatch
#
# This program is free software: you can redistribute it and/or modify
# it under the terms of the GNU General Public License as published by
# the Free Software Foundation, either version 3 of the License, or
# (at your option) any later version.
#
# This program is distributed in the hope that it will be useful,
# but WITHOUT ANY WARRANTY; without even the implied warranty of
# MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
# GNU General Public License for more details.
#
# You should have received a copy of the GNU General Public License
# along with this program.  If not, see <http://www.gnu.org/licenses/>.

import sys
import itertools
import collections
import argparse

"""
## Stream format:
  Initially starts in PB8 mode.
  In PB8 mode:
    00000000        : 0x00 8 times.
    01111111        : 0xff 8 times.
    0nnnnnnn ...    : For each bit in the pb8 control byte,
                      0 is a new byte, 1 is the previous byte.
  In BG mode:
    0nnnnnnn        : 128-N Run of BG
  In both modes:
    10011111 xx     : Switch to BG mode and set BG to X.
    100nnnnn xx     : 32-N incrementing run starting at X.
    10111111        : Switch to pb8 mode.
    10111110 xx yy  : Set PPU_ADDR to yyxx
    101nnnnn xx yy  : For 32-N times, emit alternately X and Y.
    110nnnnn ...    : 32-N literal bytes.
    11111111        : End stream.
    111nnnnn xx     : 32-N run of X.
"""

# I'm using this generator function pattern for the encoders
# because this would closely follow the 6502 assembly logic
# of writing values to NES PPU_DATA port.
def pbj_decode(data):
    run_type = None
    count = 0
    d = None
    bg = None
    pb8_mode = True
    for i in data:
        if count > 0:
            if run_type == 'lit':
                yield i
                count -= 1
            elif run_type == 'run':
                for _ in range(count):
                    yield i
                count = 0
            elif run_type == 'inc':
                if count <= 1:
                    pb8_mode = False
                    bg = i
                else:
                    for _ in range(count):
                        yield i
                        i = (i + 1) & 0xff
                count = 0
            elif run_type == 'dbl':
                d = i
                run_type = 'dbl_2ndbyte'
            elif run_type == 'dbl_2ndbyte':
                if count == 2:
                    #run_type = 'Set_PPU_ADDR'
                    yield ['PPU_ADDR', (i<<8 | d)]
                else:
                    for _ in range(count):
                        yield d
                        d, i = i, d
                count = 0
            elif run_type == 'pb8_plane':
                while True:
                    # assume bit 7 is set
                    yield i
                    count -= 1
                    d = (d << 1) & 0xff
                    if (d & 0x80) == 0x00 or count == 0:
                        break
            else:
                ##this would be an error
                return
        else:
            if (i & 0b10000000) == 0b00000000:
                if pb8_mode:
                    d = i
                    run_type = 'pb8_plane'
                    count = 8
                    if i == 0b00000000:
                        for _ in range(count):
                            yield 0x00
                        count = 0
                    elif i == 0b01111111:
                        for _ in range(count):
                            yield 0xff
                        count = 0
                else:
                    count = 128 - (i & 0b01111111)
                    for _ in range(count):
                        yield bg
                    count = 0
            else:
                count = 32 - (i & 0b00011111)
                run_type = ['inc','dbl','lit','run'][(i & 0b01100000) >> 5]
                if run_type == 'dbl' and count <= 1:
                    pb8_mode = True
                    count = 0
                if run_type == 'run' and count <= 1:
                    return
    # TODO: warn that stream ended before end marker.

def pbj_encode(data, omit_end_marker=False):
    input_buffer = collections.deque(maxlen=4)
    literals = bytearray()
    run_length = 0
    run_value = 0
    run_type = None
    bg = None

    for byte in itertools.chain(data, [None, None]):
        if run_length > 0:
            if run_type == 'Run' and (byte != run_value or run_length >= 128):
                if run_value == bg:
                    #if run_length == 1:
                    #    print(bg, end=' ', file=sys.stderr)
                    #    sys.stderr.flush()
                    yield (128 - run_length) | 0b00000000
                elif run_value != bg and run_length > 32:
                    bg = run_value
                    yield 0b10011111
                    yield bg
                    yield (128 - run_length) | 0b00000000
                elif bg == None and run_value == 0 and run_length == 8:
                    yield 0b00000000
                elif bg == None and run_value == 0xff and run_length == 8:
                    yield 0b01111111
                else:
                    yield (32 - run_length) | 0b11100000
                    yield run_value
                if byte is not None:
                    input_buffer.append(byte)
                run_length = 0
                run_type = None
            elif ((run_type == 'Inc') and (run_length == 2) and
                    (byte == (run_value)&0xff)):
                run_type = 'Dbl'
                run_value = [(run_value+1)&0xff, run_value]
                run_length = 3
            elif ((run_type == 'Inc') and
                    ((byte != (run_value+run_length)&0xff) or run_length >= 32)):
                yield (32 - run_length) | 0b10000000
                yield run_value
                if byte is not None:
                    input_buffer.append(byte)
                run_length = 0
                run_type = None
            elif run_type == 'Dbl' and (byte != run_value[0] or run_length >= 32):
                yield (32 - run_length) | 0b10100000
                if run_length & 0x01:
                    run_value[0], run_value[1] = run_value[1], run_value[0]
                yield run_value[0]
                yield run_value[1]
                if byte is not None:
                    input_buffer.append(byte)
                run_length = 0
                run_type = None
            else:
                run_length += 1
                if run_type == 'Dbl':
                    run_value[0], run_value[1] = run_value[1], run_value[0]
        else:
            if byte is not None:
                input_buffer.append(byte)
            if (len(input_buffer) == 2) and (input_buffer[0] == input_buffer[1]):
                run_type = 'Run'
            elif (len(input_buffer) == 2) and ((input_buffer[0]+1)&0xff == input_buffer[1]):
                run_type = 'Inc'
            elif (len(input_buffer) == 3) and (input_buffer[0] == input_buffer[2]):
                run_type = 'Dbl'
            elif (len(input_buffer) >= 4) and (input_buffer[0] == input_buffer[2]) and (input_buffer[1] == input_buffer[3]):
                run_type = 'Dbl'
            elif len(input_buffer) >= 3:
                if input_buffer[-3] == input_buffer[-2] == input_buffer[-1]:
                    run_type = 'Run'
                elif (input_buffer[-3]+2)&0xff == (input_buffer[-2]+1)&0xff == input_buffer[-1]:
                    run_type = 'Inc'
            if run_type == 'Run':
                run_length = 1
                while ((len(input_buffer) >= 2) and
                        (input_buffer[-2] == input_buffer[-1])):
                    run_length += 1
                    input_buffer.pop()
                run_value = input_buffer.pop()
            elif run_type == 'Inc':
                run_length = 1
                while ((len(input_buffer) >= 2) and
                        ((input_buffer[-2]+1)&0xff == input_buffer[-1])):
                    run_length += 1
                    input_buffer.pop()
                run_value = input_buffer.pop()
            elif run_type == 'Dbl':
                run_length = 2
                run_value = [input_buffer[-2], input_buffer[-1]]
                while ((len(input_buffer) >= 3) and
                        (input_buffer[-3] == input_buffer[-1])):
                    run_length += 1
                    input_buffer.pop()
                input_buffer.pop()
                input_buffer.pop()
            if len(input_buffer) >= 4:
                literals.append(input_buffer.popleft())
            if run_length > 0 or len(literals) >= 32 or byte is None:
                while (len(input_buffer) > 0 and
                        len(literals) < 32):
                    literals.append(input_buffer.popleft())
                if len(literals) > 0:
                    if all(i == bg for i in literals):
                        #if len(literals) == 1:
                        #    print(bg, end=' ', file=sys.stderr)
                        #    sys.stderr.flush()
                        yield (128 - len(literals)) | 0b00000000
                    else:
                        yield (32 - len(literals)) | 0b11000000
                        for i in literals:
                            yield i
                    literals.clear()
    if not omit_end_marker:
        yield 0xff

def pbj_encode_pb8(data, omit_end_marker=False):
    plane = bytearray()
    literals = bytearray()
    for byte in data:
        plane.append(byte)
        if len(plane) == 8:
            coded_plane = bytearray([0])
            prev_i = None
            for i in plane:
                coded_plane[0] = (coded_plane[0] << 1) & 0xff
                if prev_i != i:
                    coded_plane.append(i)
                    prev_i = i
                else:
                    coded_plane[0] = coded_plane[0] | 1
            if len(literals) >= 32 or (len(literals) > 0 and coded_plane[0] != 0x00):
                #print('printed: ', literals, file=sys.stderr)
                yield (32 - len(literals)) | 0b11000000
                for i in literals:
                    yield i
                literals.clear()
            if coded_plane[0] == 0x00:
                literals.extend(plane)
            elif coded_plane[0] == 0x7f:
                if coded_plane[1] == 0x00:
                    yield 0x00
                elif coded_plane[1] == 0xff:
                    yield 0x7f
                else:
                    yield (32 - 8) | 0b11100000
                    yield coded_plane[1]
            else:
                for i in coded_plane:
                    yield i
            plane.clear()
    if len(literals) > 0:
        yield (32 - len(literals)) | 0b11000000
        for i in literals:
            yield i
        literals.clear()
    yield from pbj_encode(plane, omit_end_marker)

def file_bytes(in_file):
    while True:
        c = in_file.read(1)
        if not c:
            return
        yield c[0]

parser = argparse.ArgumentParser(description='Encode/Decode PBJ', usage='%(prog)s [-d] [options] -o output [-i] input')
parser.add_argument('--version', action='version', version='%(prog)s 1.0')
parser.add_argument('input', metavar='files', help='Input files', nargs='*')
parser.add_argument('-o', '--output', metavar='file', help='Output file')
parser.add_argument('-d', '--decompress', help='Decode the input file.', action='store_true')
parser.add_argument('-p', '--pb8', help='Force pb8 planes for all output.', action='store_true')
parser.add_argument('--input-bin', help='The input file is a "bin" type.', action='store_true')
parser.add_argument('--omit-end-marker', help='Don\'t Write the 0xff byte at the end of the compressed output.', action='store_true')
## TODO: expand bin file encoding to allow for placing diffrent segments
## into diffrent ppu addresses.
#parser.add_argument('--as-bin-files', help='Encode only the first nametable at 0x1800 to 0x1bff', action='store_true')
## TODO: have a mode to insert end stream bytes when the decoder would exceed
## a certain number of 6502 cycles. Useful for animations in vblank.
options = parser.parse_args()

if '-' not in options.input and not sys.stdin.isatty():
    options.input.append('-')

if options.output is None and not sys.stdout.isatty():
    options.output = '-'

if not options.input or not options.output:
    sys.exit(parser.format_help())

if options.output == '-':
    output_file = sys.stdout.buffer
else:
    output_file = open(options.output, 'wb')

for fn in options.input:
    if fn == '-':
        input_file = sys.stdin.buffer
    else:
        input_file = open(fn, 'rb')

    if options.decompress:
        for c in pbj_decode(file_bytes(input_file)):
            output_file.write(bytes([c]))
    elif options.input_bin:
        # TODO: turn this hack into a real file parser.
        input_data = input_file.read(8192)
        index_map = []
        tiles = []
        for i in input_data[0x1800:0x1bc0]:
            tile = input_data[i*16:(i+1)*16]
            if tile not in tiles:
                tiles.append(tile)
            index_map.append(tiles.index(tile))
        pal_data = input_data[0x1e00:0x1e10]
        if pal_data == b'\x00'*16 or pal_data == b'\xff'*16:
            pal_data = input_data[0x1f00:0x1f10]
        #namdata = input_data[0x1800:0x1c00]
        #num_tiles = 1 + max(namdata[:0x03c0])
        #chrdata = input_data[0x0000:16 * num_tiles]
        #paldata = input_data[0x1e00:0x1e10]
        for c in b'\xbe\xe0\x3f':
            output_file.write(bytes([c]))
        for c in pbj_encode(pal_data, omit_end_marker=True):
            output_file.write(bytes([c]))
        output_file.write(b'\xf0')
        output_file.write(pal_data[0:1])
        for c in pbj_encode_pb8(itertools.chain(*tiles), omit_end_marker=True):
            output_file.write(bytes([c]))
        for c in b'\xbe\x00\x20':
            output_file.write(bytes([c]))
        for c in pbj_encode(itertools.chain(index_map, input_data[0x1bc0:0x1c00]), omit_end_marker=True):
            output_file.write(bytes([c]))
        output_file.write(b'\xff')
    elif options.pb8:
        for c in pbj_encode_pb8(file_bytes(input_file), options.omit_end_marker):
            output_file.write(bytes([c]))
    else:
        for c in pbj_encode(file_bytes(input_file), options.omit_end_marker):
            output_file.write(bytes([c]))

    input_file.close()

output_file.close()

