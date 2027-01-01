# SDDM OVERDOSE

<audio id="sddm-click-sound" src="./Sounds/buttom.ogg" preload="auto"></audio>

# 这是什么

这是[主播女孩重度依赖](https://needygirl-anime.com/)风格的主题哦！

现在，它支持<font color=#fdebfd id="sddm-sound-trigger">**音效**</font>

<script>
document.addEventListener('click', (e) => {
  if (e.target.closest('#sddm-sound-trigger')) {
    const sound = document.getElementById('sddm-click-sound');
    if (sound) {
      sound.currentTime = 0;
      sound.play().catch(err => console.error('播放失败:', err));
    }
  }
});
</script>

### <font color=#815cda>**✟升天✟**</font>

# FAQ

## 

## 没有音效

通常是因为`sddm`用户的音频服务没有正确配置。

执行如下命令即可修复：

```bash
sudo machinectl shell sddm@ /bin/bash
systemctl --user --now enable pipewire.socket pipewire.service wireplumber.service
exit
```
