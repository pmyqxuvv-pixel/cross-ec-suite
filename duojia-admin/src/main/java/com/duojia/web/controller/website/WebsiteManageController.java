package com.duojia.web.controller.website;

import jakarta.validation.Valid;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.PositiveOrZero;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;
import com.duojia.common.annotation.Log;
import com.duojia.common.core.controller.BaseController;
import com.duojia.common.core.domain.AjaxResult;
import com.duojia.common.enums.BusinessType;
import com.duojia.system.domain.WebsiteContent;
import com.duojia.system.service.WebsiteContentService;

@RestController
@RequestMapping("/website/manage/content")
public class WebsiteManageController extends BaseController
{
    private final WebsiteContentService contentService;

    public WebsiteManageController(WebsiteContentService contentService)
    {
        this.contentService = contentService;
    }

    @PreAuthorize("@ss.hasPermi('website:content:query')")
    @GetMapping
    public AjaxResult getDraft()
    {
        return success(contentService.getDraft());
    }

    @PreAuthorize("@ss.hasPermi('website:content:edit')")
    @Log(title = "官网草稿", businessType = BusinessType.UPDATE, isSaveRequestData = false, isSaveResponseData = false)
    @PutMapping
    public AjaxResult saveDraft(@Valid @RequestBody DraftRequest request)
    {
        return success(contentService.saveDraft(request.revision(), request.content(), getUsername()));
    }

    @PreAuthorize("@ss.hasPermi('website:content:publish')")
    @Log(title = "官网发布", businessType = BusinessType.UPDATE, isSaveRequestData = false, isSaveResponseData = false)
    @PostMapping("/publish")
    public AjaxResult publish(@Valid @RequestBody PublishRequest request)
    {
        return success(contentService.publish(request.revision(), getUsername()));
    }

    public record DraftRequest(
            @NotNull(message = "缺少版本号") @PositiveOrZero(message = "版本号无效") Long revision,
            @NotNull(message = "缺少官网内容") WebsiteContent content)
    {
    }

    public record PublishRequest(
            @NotNull(message = "缺少版本号") @PositiveOrZero(message = "版本号无效") Long revision)
    {
    }
}
