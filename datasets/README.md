# Veri Setleri

Bu klasör, IMS Bearing Data Center veri setlerini barındırmak için ayrılmıştır.
Büyük dosya boyutları nedeniyle ham veriler repo'ya dahil edilmemiştir (bkz. `.gitignore`).

## Kurulum

1. IMS Bearing veri setini indirin (örn. NASA Prognostics Data Repository).
2. İndirdiğiniz test klasörlerini bu dizinin altına şu isimlerle yerleştirin:

```
datasets/
    1st_test/
    2nd_test/
    4th_test/
```

3. Klasör isimleri `BearingApp.m` içindeki `TestDropDown.Items` ve `Main_Step1.m`
   içindeki `selectedDataset` değişkeniyle birebir eşleşmelidir.

Bu adımdan sonra hem `app/BearingApp.m` hem `training/Main_Step1.m` hem de
`legacy/Live_Simulation_v4.m` otomatik olarak bu klasörü bulur — herhangi bir
yol (path) değişikliği yapmanıza gerek yoktur.
