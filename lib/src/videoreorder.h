// SPDX-License-Identifier: LicenseRef-AGPL-3.0-only-OpenSSL

#ifndef CHIAKI_VIDEO_REORDER_H
#define CHIAKI_VIDEO_REORDER_H

#include <chiaki/takion.h>

#define VIDEO_WAIT_DEFAULT_US 16000
#define VIDEO_WAIT_MIN_US 8000
#define VIDEO_WAIT_MAX_US 36000
#define VIDEO_WAIT_RESET_US 20000000

static inline void video_reorder_init(ChiakiVideoReorder *r, bool adaptive)
{
	*r = (ChiakiVideoReorder){ .adaptive = adaptive, .wait_us = VIDEO_WAIT_DEFAULT_US };
}

// Learn only from the missing head or a packet we actually skipped. Ordinary
// inter-frame pauses and duplicate packets say nothing about reordering.
static inline void video_reorder_arrival(ChiakiVideoReorder *r, uint16_t head, uint16_t index, int64_t now)
{
	if(!r->adaptive)
		return;

	int64_t start;
	if(r->deadline_us && index == head)
		start = r->start_us;
	else if((uint16_t)(index - r->skipped_first) < r->skipped_count)
	{
		start = r->skipped_start_us;
		r->skipped_count = 0;
	}
	else
		return;

	int64_t delay = now - start;
	if(delay < 0 || delay > VIDEO_WAIT_MAX_US)
		return;
	// Leave 4 ms of headroom for similar gaps. Freeze the current deadline.
	int64_t target = delay + 4000;
	if(target > r->wait_us)
	{
		r->wait_us = target > VIDEO_WAIT_MAX_US ? VIDEO_WAIT_MAX_US : target;
		r->updated_us = now;
	}
}

static inline uint64_t video_reorder_timeout_ms(const ChiakiVideoReorder *r, int64_t now)
{
	if(!r->deadline_us)
		return UINT64_MAX;
	return now >= r->deadline_us ? 0 : (uint64_t)(r->deadline_us - now + 999) / 1000;
}

// Called after pulling all consecutive packets. A non-empty queue now starts
// with a hole. Share one deadline across holes already buffered in this burst.
static inline uint64_t video_reorder_skip(ChiakiVideoReorder *r, ChiakiReorderQueue *q, int64_t now)
{
	if(!q->count)
	{
		r->deadline_us = 0;
		return 0;
	}
	if(!r->deadline_us)
	{
		if(now - r->updated_us >= VIDEO_WAIT_RESET_US)
			r->wait_us = VIDEO_WAIT_DEFAULT_US;
		r->start_us = now;
		r->deadline_us = now + r->wait_us;
		return 0;
	}
	if(now < r->deadline_us)
		return 0;

	uint64_t skipped = 0, seq;
	void *entry;
	while(skipped < q->count && !chiaki_reorder_queue_peek(q, skipped, &seq, &entry))
		skipped++;

	if(r->adaptive && skipped)
	{
		// Repeated unrecovered gaps favor quicker FEC. Charge once per burst.
		if(r->skipped_start_us != r->start_us || !r->skipped_count)
		{
			r->wait_us -= 2000;
			if(r->wait_us < VIDEO_WAIT_MIN_US)
				r->wait_us = VIDEO_WAIT_MIN_US;
			r->updated_us = now;
		}
		r->skipped_start_us = r->start_us;
		r->skipped_first = (uint16_t)q->begin;
		r->skipped_count = (uint16_t)skipped;
	}
	q->begin = q->seq_num_add(q->begin, skipped);
	q->count -= skipped;
	if(!q->count || !r->adaptive)
		r->deadline_us = 0;
	return skipped;
}

#endif
