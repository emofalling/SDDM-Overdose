# SDDM OVERDOSE

![](./Previews/discover.png)

# 这是什么

这是[主播女孩重度依赖](https://needygirl-anime.com/)风格的主题哦！

支持<font color=#fdebfd>**音效**</font>！


# FAQ

## 调整缩放比率

修改`config.conf`即可实现：
```
Scale=2 # 放大2倍
```

## 没有音效

通常是因为`sddm`用户的音频服务没有正确配置。

执行如下命令即可修复：

```bash
sudo machinectl shell sddm@ /bin/bash
systemctl --user --now enable pipewire.socket pipewire.service wireplumber.service
exit
```

---

### <font color=#815cda>**✟升天✟**</font>