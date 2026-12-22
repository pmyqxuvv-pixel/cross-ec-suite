package com.duojia.system.domain;

import java.time.LocalDateTime;

public record WebsiteContentRow(
        String draftJson,
        String publishedJson,
        long revision,
        LocalDateTime publishedAt)
{
}
