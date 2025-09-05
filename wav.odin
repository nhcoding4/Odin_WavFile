package main

import "core:fmt"
import "core:mem"
import "core:os"

WavHeader :: struct {
	chunk_id:       [4]u8,
	chunk_size:     u32,
	format:         [4]u8,
	fmt_chunk_id:   [4]u8,
	fmt_chunk_size: u32,
	audio_format:   u16,
	num_channels:   u16,
	sample_rate:    u32,
	byte_rate:      u32,
	block_align:    u16,
	bps:            u16,
	datachunk_id:   [4]u8,
	datachunk_size: u32,
}

create_header :: proc(
	chunk_size, sample_rate, num_channels, bps, datachunk_size: int,
) -> WavHeader {
	header := WavHeader {
		chunk_id       = [4]u8{'R', 'I', 'F', 'F'},
		chunk_size     = u32(chunk_size),
		format         = [4]u8{'W', 'A', 'V', 'E'},
		fmt_chunk_id   = [4]u8{'f', 'm', 't', ' '},
		fmt_chunk_size = 16,
		audio_format   = 1,
		num_channels   = u16(num_channels),
		sample_rate    = u32(sample_rate),
		block_align    = u16(num_channels) * (u16(bps) / 8),
		bps            = u16(bps),
		datachunk_id   = [4]u8{'d', 'a', 't', 'a'},
		datachunk_size = u32(datachunk_size),
	}
	header.byte_rate = u32(sample_rate) * u32(num_channels) * (header.fmt_chunk_size / 8)

	return header
}

write_file :: proc(
	header: ^WavHeader,
	data: []u8,
	save_path: string,
	allocator := context.allocator,
) {
	save_path := fmt.tprintf("%v.wav", save_path)

	// Turn header into bytes
	header_bytes := [size_of(WavHeader)]byte{}
	mem.copy(&header_bytes, header, size_of(WavHeader))

	// Combine header and sound data
	buffer := make([dynamic]byte, allocator)
	append(&buffer, ..header_bytes[:])
	append(&buffer, ..data[:])

	if !os.write_entire_file(save_path, buffer[:]) {
		fmt.eprintfln("Error: Failed to write file to: %v", save_path)
	} else {
		fmt.printfln("Successfully wrote file to path: %v", save_path)
	}
}
