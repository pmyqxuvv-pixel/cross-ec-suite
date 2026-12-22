package com.duojia.system.service;

import java.net.URI;
import java.time.LocalDateTime;
import java.util.Objects;
import java.util.regex.Pattern;
import jakarta.validation.Validator;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import com.duojia.common.exception.ServiceException;
import com.duojia.system.domain.WebsiteContent;
import com.duojia.system.domain.WebsiteContentRow;
import com.duojia.system.mapper.WebsiteContentMapper;
import tools.jackson.core.JacksonException;
import tools.jackson.databind.ObjectMapper;

@Service
public class WebsiteContentService
{
    private static final Pattern MEDIA_PATH =
            Pattern.compile("(?:/profile/upload/|/website-media/)(?:[a-zA-Z0-9_.-]+/)*[a-zA-Z0-9_.-]+");

    private final WebsiteContentMapper mapper;
    private final ObjectMapper objectMapper;
    private final Validator validator;

    public WebsiteContentService(WebsiteContentMapper mapper, ObjectMapper objectMapper, Validator validator)
    {
        this.mapper = mapper;
        this.objectMapper = objectMapper;
        this.validator = validator;
    }

    public WebsiteContent getPublished()
    {
        return readContent(mapper.selectPublished());
    }

    public Snapshot getDraft()
    {
        return snapshot(requireDraft());
    }

    @Transactional
    public Snapshot saveDraft(long revision, WebsiteContent content, String username)
    {
        validate(content);
        if (mapper.updateDraft(revision, writeContent(content), username) != 1)
        {
            throw revisionConflict();
        }
        return getDraft();
    }

    @Transactional
    public Snapshot publish(long revision, String username)
    {
        WebsiteContentRow draft = requireDraft();
        if (draft.revision() != revision)
        {
            throw revisionConflict();
        }
        validate(readContent(draft.draftJson()));
        if (mapper.publish(revision, username) != 1)
        {
            throw revisionConflict();
        }
        return getDraft();
    }

    private WebsiteContentRow requireDraft()
    {
        WebsiteContentRow row = mapper.selectDraft();
        if (row == null)
        {
            throw new ServiceException("官网内容尚未初始化");
        }
        return row;
    }

    private Snapshot snapshot(WebsiteContentRow row)
    {
        return new Snapshot(row.revision(), readContent(row.draftJson()), row.publishedAt(),
                !Objects.equals(row.draftJson(), row.publishedJson()));
    }

    private WebsiteContent readContent(String json)
    {
        if (json == null)
        {
            return null;
        }
        try
        {
            return objectMapper.readValue(json, WebsiteContent.class);
        }
        catch (JacksonException e)
        {
            throw new ServiceException("官网内容读取失败");
        }
    }

    private String writeContent(WebsiteContent content)
    {
        try
        {
            return objectMapper.writeValueAsString(content);
        }
        catch (JacksonException e)
        {
            throw new ServiceException("官网内容保存失败");
        }
    }

    private void validate(WebsiteContent content)
    {
        if (content == null)
        {
            throw new ServiceException("请填写官网内容");
        }
        validator.validate(content).stream().findFirst().ifPresent(violation -> {
            throw new ServiceException(violation.getMessage());
        });
        validateMedia(content.logo(), "网站标志");
        validateMedia(content.about().image(), "公司介绍图片");
        validateMedia(content.contact().qrImage(), "联系二维码");
        content.hero().forEach(item -> validateMedia(item.image(), "轮播图片"));
        content.services().forEach(item -> validateMedia(item.image(), "业务图片"));
    }

    private void validateMedia(String value, String label)
    {
        if (value == null || value.isBlank())
        {
            return;
        }
        try
        {
            URI uri = URI.create(value);
            String scheme = uri.getScheme();
            if (uri.getHost() != null && uri.getRawUserInfo() == null
                    && ("https".equalsIgnoreCase(scheme) || "http".equalsIgnoreCase(scheme)))
            {
                return;
            }
            if (MEDIA_PATH.matcher(value).matches() && uri.normalize().equals(uri))
            {
                return;
            }
        }
        catch (IllegalArgumentException ignored)
        {
            // Present the same field-specific error for malformed and unsupported addresses.
        }
        throw new ServiceException(label + "须使用上传图片、官网素材或有效的 HTTP(S) 地址");
    }

    private ServiceException revisionConflict()
    {
        return new ServiceException("官网内容已由其他操作更新，请刷新后重试", 409);
    }

    public record Snapshot(long revision, WebsiteContent content, LocalDateTime publishedAt, boolean hasUnpublishedChanges)
    {
    }
}
