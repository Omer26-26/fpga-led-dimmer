# FPGA LED Dimmer

İki butonla LED parlaklığını beş kademede ayarlayan, sentezlenebilir bir Verilog başlangıç projesi. Kart olmadan Icarus Verilog ile test edilebilir.

| Kademe | PWM yüksek çevrim | Parlaklık |
| --- | ---: | ---: |
| 0 | 0/256 | %0 |
| 1 | 64/256 | %25 |
| 2 (açılış) | 128/256 | %50 |
| 3 | 192/256 | %75 |
| 4 | 256/256 | %100 |

## Dosyalar

- `src/debouncer.v`: Butonu iki flip-flop ile saat alanına alır ve `CLK_CYCLES` boyunca kararlı kalınca durumunu değiştirir.
- `src/pwm_led.v`: 8 bit sayaçla PWM üretir; `PWM_PRESCALE` bir saat bölücüsüdür. Dokuz bit duty eşiği sayesinde %100 tam açıktır.
- `src/top_led_dimmer.v`: İki butonun temiz yükselen kenarlarıyla kademeyi değiştirir. Basılı tutmak tekrar sayılmaz. İki butona aynı anda basılırsa artırma önceliklidir.
- `sim/tb_top_led_dimmer.v`: Buton sıçraması, kısa gürültü, kademe sınırları ve beş PWM görev döngüsünü otomatik doğrular; `sim.vcd` dalga dosyası yazar.
- `constraints/example.xdc`: 50 MHz saat ve karta göre doldurulacak pin şablonu.

## Simülasyon

Icarus Verilog (`iverilog` ve `vvp`) kurulduktan sonra depo kökünde:

```sh
iverilog -g2012 -Wall -s tb_top_led_dimmer -o sim/tb.out src/debouncer.v src/pwm_led.v src/top_led_dimmer.v sim/tb_top_led_dimmer.v
vvp sim/tb.out
```

Başarılı çalışmada `PASS: ... level/PWM checks` görülür. İsterseniz `sim.vcd` dosyasını GTKWave ile açabilirsiniz. GitHub Actions aynı testi her push ve pull request için çalıştırır.

## FPGA'ya uyarlama

Üst modül `top_led_dimmer` girişleri `clk`, aktif düşük `rst_n`, aktif yüksek `btn_up_raw`, aktif yüksek `btn_down_raw`; çıkışı aktif yüksek `led_pwm` şeklindedir. Kartınızdaki buton veya LED aktif düşükse sinyali tersleyin. `constraints/example.xdc` içindeki pinleri ve I/O standardını kart kılavuzuna göre doldurun.

Varsayılan `DEBOUNCE_CYCLES=500_000`, 50 MHz saatte 10 ms filtre süresidir. Varsayılan `PWM_PRESCALE=256`, aynı saatte yaklaşık 763 Hz PWM üretir (`f_PWM = f_clk / (256 × PWM_PRESCALE)`). Testbench hızlı çalışmak için bu iki parametreyi sırasıyla 4 ve 1 yapar. Gerçek kartta parametreleri saat frekansınıza göre seçin; her ikisi de en az 1 olmalıdır.
