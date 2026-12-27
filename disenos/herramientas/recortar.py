#!/usr/bin/env python3
"""Separa cada diseño de las láminas: fondo transparente (listo para usar) y fondo gris (para mirar o modelar).
Uso: recortar.py <carpeta de láminas originales> <carpeta de modelos isnet>
Los modelos son los de rembg (isnet-general-use.onnx)."""
import sys,os,glob
import numpy as np, cv2, onnxruntime as ort
from PIL import Image
from piezas import PIEZAS,CUADROS
SRC,MODELOS=sys.argv[1:3]
SOLO=sys.argv[3] if len(sys.argv)>3 else ''
ROOT=os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
GRIS=(142,144,150)
opt=ort.SessionOptions(); opt.intra_op_num_threads=3
net=ort.InferenceSession(os.path.join(MODELOS,'isnet-general-use.onnx'),opt,providers=['CPUExecutionProvider'])
hojas=[Image.open(f).convert('RGB') for f in sorted(glob.glob(os.path.join(SRC,'*.png'))) if 'eca3aad6' not in f]
def mascara(im):
    a=np.asarray(im.resize((1024,1024),Image.LANCZOS)).astype(np.float32)
    a=(a/max(a.max(),1)-.5).transpose(2,0,1)[None]
    m=net.run(None,{net.get_inputs()[0].name:a})[0][0,0]
    m=(m-m.min())/(m.max()-m.min()+1e-6)
    return cv2.resize(m,im.size,interpolation=cv2.INTER_LINEAR)
def principal(m):
    # Conserva las partes grandes; tira migas del fondo.
    n,lab,st,_=cv2.connectedComponentsWithStats((m>.35).astype(np.uint8),connectivity=8)
    if n<2:return m
    big=st[1:,cv2.CC_STAT_AREA].max()
    keep=np.isin(lab,[i for i in range(1,n) if st[i,cv2.CC_STAT_AREA]>big*.06])
    return m*cv2.dilate(keep.astype(np.uint8),np.ones((3,3)))
def contorno(im):
    # Piezas mezcladas con el paisaje: separa por color partiendo del recuadro.
    a=cv2.cvtColor(np.asarray(im),cv2.COLOR_RGB2BGR); a=cv2.resize(a,None,fx=.5,fy=.5,interpolation=cv2.INTER_AREA)
    h,w=a.shape[:2]; g=np.zeros((h,w),np.uint8); g[:]=cv2.GC_PR_BGD
    cv2.ellipse(g,(w//2,h//2),(int(w*.44),int(h*.46)),0,0,360,int(cv2.GC_PR_FGD),-1)
    e=max(2,w//60); g[:e]=g[:,:e]=g[:,-e:]=cv2.GC_BGD
    cv2.grabCut(a,g,None,np.zeros((1,65)),np.zeros((1,65)),6,cv2.GC_INIT_WITH_MASK)
    m=cv2.morphologyEx(np.isin(g,(1,3)).astype(np.uint8),cv2.MORPH_OPEN,np.ones((3,3)))
    return cv2.GaussianBlur(cv2.resize(m.astype(np.float32),im.size),(5,5),0)
dudosas=[]
for line in PIEZAS.strip().split('\n'):
    h,dest,name,box=line.split('|'); x0,y0,x1,y1=map(int,box.split())
    if SOLO and SOLO not in dest+'/'+name:continue
    im=hojas[int(h)-1].crop((x0,y0,x1,y1)); esc=max(1.,min(4.,512/max(im.size)))
    im=im.resize((round(im.width*esc),round(im.height*esc)),Image.LANCZOS)
    # Margen con el color del borde para que el modelo no corte la pieza.
    pad=max(im.size)//10
    big=Image.fromarray(cv2.copyMakeBorder(np.asarray(im),pad,pad,pad,pad,cv2.BORDER_REPLICATE))
    m=principal(np.clip((mascara(big)-.12)/.76,0,1))[pad:-pad,pad:-pad]
    if (m>.5).mean()<.13:m=principal(contorno(im))
    if '/iconos' in dest:
        solid=(m>.5).astype(np.uint8); out,_=cv2.findContours(solid,cv2.RETR_EXTERNAL,cv2.CHAIN_APPROX_NONE)
        full=np.zeros_like(solid); cv2.drawContours(full,out,-1,1,-1); m=np.maximum(m,full.astype(np.float32))
    cover=(m>.5).mean()
    if cover<.12 or cover>.93:dudosas.append((dest+'/'+name,round(float(cover),2)))
    rgba=np.dstack([np.asarray(im),(m*255).astype(np.uint8)])
    ys,xs=np.where(m>.1)
    if len(xs):rgba=rgba[ys.min():ys.max()+1,xs.min():xs.max()+1]
    cut=Image.fromarray(rgba,'RGBA')
    side=round(max(cut.size)*1.16); card=Image.new('RGB',(side,side),GRIS)
    card.paste(cut,((side-cut.width)//2,(side-cut.height)//2),cut)
    for kind,pic,ext in (('transparente',cut,'png'),('gris',card,'jpg')):
        out=os.path.join(ROOT,dest.split('/')[0],kind,*dest.split('/')[1:]); os.makedirs(out,exist_ok=True)
        if ext=='png':pic.quantize(256,method=Image.Quantize.FASTOCTREE).save(os.path.join(out,name+'.png'),optimize=True) if dest.startswith('3d') else pic.save(os.path.join(out,name+'.png'),optimize=True)
        else:pic.save(os.path.join(out,name+'.jpg'),quality=90)
if not SOLO:
    out=os.path.join(ROOT,'ambientes'); os.makedirs(out,exist_ok=True)
    for line in CUADROS.strip().split('\n'):
        h,name,box=line.split('|'); im=hojas[int(h)-1].crop(tuple(map(int,box.split())))
        esc=max(1.,min(2.,900/max(im.size))); im=im.resize((round(im.width*esc),round(im.height*esc)),Image.LANCZOS)
        mg=round(max(im.size)*.04); card=Image.new('RGB',(im.width+2*mg,im.height+2*mg),GRIS); card.paste(im,(mg,mg)); card.save(os.path.join(out,name+'.jpg'),quality=88)
print('dudosas',dudosas)
