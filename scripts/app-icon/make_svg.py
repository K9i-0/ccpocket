import sys
# mode: full (black bg), fg (transparent, adaptive safe zone), mono (white silhouette)
mode=sys.argv[1]
S=1024
centers=[(292,738),(512,512),(732,286)]
R_OUT,R_IN=128,84
scale={'full':0.94,'fg':0.62,'mono':0.9}[mode]
def tr(x,y): return (S/2+(x-S/2)*scale, S/2+(y-S/2)*scale)
o=[]
o.append(f'<svg xmlns="http://www.w3.org/2000/svg" width="{S}" height="{S}" viewBox="0 0 {S} {S}">')
o.append('''<defs>
<linearGradient id="mid" gradientUnits="userSpaceOnUse" x1="%f" y1="%f" x2="%f" y2="%f">
<stop offset="0.38" stop-color="#FF7A45"/><stop offset="0.62" stop-color="#2EE496"/></linearGradient>
<linearGradient id="midc" gradientUnits="userSpaceOnUse" x1="%f" y1="%f" x2="%f" y2="%f">
<stop offset="0.38" stop-color="#FFC4A0"/><stop offset="0.62" stop-color="#B0FFD8"/></linearGradient>
<filter id="glow" x="-50%%" y="-50%%" width="200%%" height="200%%"><feGaussianBlur stdDeviation="%f"/></filter>
<filter id="glow2" x="-50%%" y="-50%%" width="200%%" height="200%%"><feGaussianBlur stdDeviation="%f"/></filter>
</defs>''' % (*tr(384,640),*tr(640,384),*tr(384,640),*tr(640,384),22*scale,6*scale))
if mode=='full': o.append(f'<rect width="{S}" height="{S}" fill="#000"/>')
cols=[("#FF7A45","#FFC4A0"),("url(#mid)","url(#midc)"),("#2EE496","#B0FFD8")]
for (cx,cy),(c,core) in zip(centers,cols):
    x,y=tr(cx,cy)
    for r in (R_OUT,R_IN):
        rr=r*scale
        if mode=='mono':
            o.append(f'<circle cx="{x}" cy="{y}" r="{rr}" fill="none" stroke="#fff" stroke-width="{26*scale}"/>')
            continue
        o.append(f'<circle cx="{x}" cy="{y}" r="{rr}" fill="none" stroke="{c}" stroke-width="{44*scale}" opacity="0.7" filter="url(#glow)"/>')
        o.append(f'<circle cx="{x}" cy="{y}" r="{rr}" fill="none" stroke="{c}" stroke-width="{24*scale}" opacity="0.95" filter="url(#glow2)"/>')
        o.append(f'<circle cx="{x}" cy="{y}" r="{rr}" fill="none" stroke="{c}" stroke-width="{18*scale}"/>')
        o.append(f'<circle cx="{x}" cy="{y}" r="{rr}" fill="none" stroke="{core}" stroke-width="{7*scale}"/>')
o.append('</svg>')
print('\n'.join(o))
