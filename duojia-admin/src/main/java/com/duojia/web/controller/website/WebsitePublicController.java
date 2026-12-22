package com.duojia.web.controller.website;

import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;
import com.duojia.common.annotation.Anonymous;
import com.duojia.common.core.domain.AjaxResult;
import com.duojia.system.service.WebsiteContentService;

@RestController
@RequestMapping("/website/public/content")
public class WebsitePublicController
{
    private final WebsiteContentService contentService;

    public WebsitePublicController(WebsiteContentService contentService)
    {
        this.contentService = contentService;
    }

    @Anonymous
    @GetMapping
    public AjaxResult getPublished()
    {
        return AjaxResult.success(contentService.getPublished());
    }
}
