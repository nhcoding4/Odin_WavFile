package main

import "core:fmt"
import "core:math"
import "core:mem"

SAMPLE_RATE :: 44100
CHANNELS :: 2
BITS_PER_SAMPLE :: 16

DURATION :: 1
MAX_AMPLITUDE :: 32760
FREQUENCY :: 250

main :: proc() {
	defer free_all(context.temp_allocator)

	// Create some sound data
	data := make([dynamic]byte, context.temp_allocator)

	for i in 0 ..< SAMPLE_RATE * DURATION {
		// A sin wave will produce some sound.
		amplitude := f64(i) / SAMPLE_RATE * MAX_AMPLITUDE
		value := math.sin((2 * math.PI * f64(i) * FREQUENCY) / SAMPLE_RATE)

		channel_1 := u16(amplitude * value / 2)
		channel_2 := u16((MAX_AMPLITUDE - amplitude) * value)

		// Turn the u16's into their byte representation
		bytes_channel_1 := transmute([2]byte)channel_1
		bytes_channel_2 := transmute([2]byte)channel_2

		append(&data, ..bytes_channel_1[:])
		append(&data, ..bytes_channel_2[:])
	}

	// Calculate chunk sizes for header
	subchunk_2_size := len(data)
	chunk_size := subchunk_2_size - 8

	header := create_header(chunk_size, SAMPLE_RATE, CHANNELS, BITS_PER_SAMPLE, subchunk_2_size)
	write_file(&header, data[:], "test", context.temp_allocator)
}
