package com.duojia.system.domain;

import java.util.List;
import jakarta.validation.Valid;
import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotEmpty;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;

/**
 * 官网的可编辑内容。文案作为纯文本展示，图片单独保存地址。
 */
public record WebsiteContent(
        @NotBlank(message = "请输入网站名称") @Size(max = 80) String siteName,
        @Size(max = 160) String tagline,
        @Size(max = 100) String seoTitle,
        @Size(max = 320) String seoDescription,
        @Size(max = 1024) String logo,
        @NotEmpty(message = "首页至少需要一张轮播图")
        @Size(max = 8) List<@NotNull @Valid Hero> hero,
        @NotNull(message = "请填写公司介绍") @Valid About about,
        @NotNull @Size(max = 16) List<@NotNull @Valid Service> services,
        @NotNull @Size(max = 30) List<@NotNull @Valid Faq> faqs,
        @NotNull(message = "缺少联系方式配置") @Valid Contact contact,
        @Size(max = 200) String footerText)
{
    public record Hero(
            @NotBlank(message = "请输入轮播标题") @Size(max = 100) String title,
            @Size(max = 320) String subtitle,
            @Size(max = 1024) String image)
    {
    }

    public record About(
            @NotBlank(message = "请输入公司介绍标题") @Size(max = 100) String title,
            @NotBlank(message = "请输入公司介绍") @Size(max = 4000) String description,
            @Size(max = 1024) String image)
    {
    }

    public record Service(
            @NotBlank(message = "请输入业务标题") @Size(max = 100) String title,
            @NotBlank(message = "请输入业务简介") @Size(max = 400) String summary,
            @Size(max = 4000) String description,
            @Size(max = 1024) String image)
    {
    }

    public record Faq(
            @NotBlank(message = "请输入常见问题") @Size(max = 180) String question,
            @NotBlank(message = "请输入常见问题的答案") @Size(max = 2000) String answer)
    {
    }

    public record Contact(
            @Size(max = 80) String phone,
            @Email(message = "联系邮箱格式不正确") @Size(max = 160) String email,
            @Size(max = 300) String address,
            @Size(max = 120) String wechat,
            @Size(max = 1024) String qrImage)
    {
    }
}
