# SDDM OVERDOSE

![](./Previews/discover.png)

# 这是什么

这是[主播女孩重度依赖](https://needygirl-anime.com/)风格的主题哦！

支持<font color=#fdebfd>**音效**</font>和BGM！

还贴心地做了 *中文*、*English*、*日本語*、*한글* 的翻译哦！


# FAQ

## 调整缩放比率

修改`config.conf`即可实现：

```
Scale=2
```

注：主题内，一个像素的物理尺寸为`Scale` * `Scale`。

## 没有BGM

为了避免用户被吓到升天，BGM默认是关闭的。

修改`config.conf`即可打开或关闭：
```
PlayBGM=true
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