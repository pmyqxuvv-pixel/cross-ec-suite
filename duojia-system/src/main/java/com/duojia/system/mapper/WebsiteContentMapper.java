package com.duojia.system.mapper;

import org.apache.ibatis.annotations.Param;
import com.duojia.system.domain.WebsiteContentRow;

public interface WebsiteContentMapper
{
    WebsiteContentRow selectDraft();

    String selectPublished();

    int updateDraft(@Param("revision") long revision, @Param("content") String content,
            @Param("username") String username);

    int publish(@Param("revision") long revision, @Param("username") String username);
}
