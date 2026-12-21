from pathlib import Path
from PIL import Image,ImageDraw
p=Path(__file__).resolve().parents[1]
a=p/'crates/app/assets/brand'
svg='''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 256 256"><defs><linearGradient id="b" x2="1" y2="1"><stop stop-color="#57d7ff"/><stop offset="1" stop-color="#3455e8"/></linearGradient></defs><rect x="12" y="12" width="232" height="232" rx="56" fill="url(#b)"/><path d="M47 88 Q47 72 63 72 H110 L128 92 H193 Q209 92 209 108 V176 Q209 192 193 192 H63 Q47 192 47 176Z" fill="#e8f7ff"/><path d="M83 112 H137 Q164 112 164 138 Q164 155 145 161 L171 181 H143 L119 161 H105 V181 H83Z M105 129 V145 H135 Q143 145 143 137 Q143 129 135 129Z" fill="#3155df" fill-rule="evenodd"/></svg>'''
(a/'arke.svg').write_text(svg,encoding='utf-8')
def render(n):
 k=1024
 im=Image.new('RGBA',(k,k));d=ImageDraw.Draw(im);q=4
 def box(t):return tuple(v*q for v in t)
 def poly(t,c):d.polygon([(x*q,y*q) for x,y in t],fill=c)
 d.rounded_rectangle(box((12,12,244,244)),radius=56*q,fill='#3867ef')
 d.rounded_rectangle(box((47,88,209,192)),radius=16*q,fill='#e8f7ff')
 poly([(47,105),(47,85),(58,72),(110,72),(129,94),(190,94),(190,111)],'#e8f7ff')
 poly([(83,112),(137,112),(157,121),(164,138),(160,151),(145,161),(171,181),(143,181),(119,161),(105,161),(105,181),(83,181)],'#3155df')
 d.rounded_rectangle(box((105,129,143,145)),radius=7*q,fill='#e8f7ff')
 return im.resize((n,n),Image.Resampling.LANCZOS)
render(32).save(a/'arke-32.png')
render(96).save(a/'arke-96.png')
render(256).save(a/'arke.ico',sizes=[(16,16),(20,20),(24,24),(32,32),(40,40),(48,48),(64,64),(96,96),(128,128),(256,256)])
