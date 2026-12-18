function texture(url){
    if(!url?.startsWith("data:image/tga"))return url;
    const bytes=Uint8Array.from(atob(url.split(",")[1]),c=>c.charCodeAt(0));
    const canvas=document.createElement("canvas"),ctx=canvas.getContext("2d");
    const width=canvas.width=bytes[12]+256*bytes[13],height=canvas.height=bytes[14]+256*bytes[15];
    const image=ctx.createImageData(width,height);
    let at=18+bytes[0];
    for(let y=0;y<height;y++){
        let pos=(bytes[17]&32?y:height-y-1)*width*4;
        for(let x=0;x<width;x++,at+=4){
            image.data[pos++]=bytes[at+2];image.data[pos++]=bytes[at+1];
            image.data[pos++]=bytes[at];image.data[pos++]=bytes[at+3];
        }
    }
    ctx.putImageData(image,0,0);
    return canvas.toDataURL();
}
const fonts=new Map(),icons=new Map();
for(const [key,url] of Object.entries(media.fonts)){
    const name="Reminder"+fonts.size;
    const face=new FontFace(name,"url("+url+")");
    document.fonts.add(face);
    fonts.set(key,name);
    face.load();
}
media.bar=texture(media.bar);
function icon(id,inline,zoom=0){
    if(!media.icons[id])return null;
    if(!icons.has(id))icons.set(id,texture(media.icons[id]));
    const holder=node("span",inline?"inlineIcon":"texture"),img=node("img");
    img.alt="";img.src=icons.get(id);
    if(zoom)img.style.transform="scale("+100/Math.max(1,100-zoom)+")";
    holder.append(img);
    return holder;
}
function formatted(parent,pattern){
    let target=parent;
    for(const part of pattern.split(/(\|T[^|]*?\|t|\|c[\da-fA-F]{8}|\|r)/g)){
        if(!part)continue;
        if(part.startsWith("|T")){
            const img=icon(part.slice(2).split(":")[0],true);
            if(img)target.append(img);
        }else if(part.startsWith("|c")){
            target=node("span");
            target.style.color="#"+part.slice(4,10)+part.slice(2,4);
            parent.append(target);
        }else if(part==="|r")target=parent;
        else target.append(part);
    }
}
const scene=$("game").parentElement;
const screenWidth=2560,screenHeight=1440;
$("game").style.width=screenWidth+"px";
$("game").style.height=screenHeight+"px";
function fit(){
    $("game").style.transform="scale("+Math.min(scene.clientWidth/screenWidth,scene.clientHeight/screenHeight)+")";
}
new ResizeObserver(fit).observe(scene);
fit();
let screenshot;
$("background").onchange=ev=>{
    const f=ev.target.files[0];
    if(!f)return;
    if(screenshot)URL.revokeObjectURL(screenshot);
    screenshot=URL.createObjectURL(f);
    $("game").style.backgroundImage="url("+screenshot+")";
};
function expand(){
    document.activeElement?.blur();
    if(document.fullscreenElement)return document.exitFullscreen();
    if(scene.classList.contains("expanded")||!scene.requestFullscreen)return scene.classList.toggle("expanded");
    scene.requestFullscreen().catch(()=>scene.classList.add("expanded"));
}
$("expand").onclick=expand;
const textStyle=layout.Text;
$("layout").textContent=(layout.saved?"Saved layout":"Default layout")+"  ·  "+screenWidth+" × "+screenHeight+"  ·  "+textStyle.Font+" "+textStyle.FontSize+
    (fonts.has(textStyle.Font)?"":" (Expressway fallback)")+"  ·  "+textStyle.Anchor+" ("+textStyle.xOffset+", "+textStyle.yOffset+")"+
    (media.missing?"  ·  "+media.missing+" missing icons":"");
const color=v=>"rgba("+v.slice(0,3).map(c=>Math.round(c*255)).join(",")+","+(v[3]??1)+")";
const ax=key=>key.includes("LEFT")?0:key.includes("RIGHT")?1:.5;
const ay=key=>key.includes("TOP")?0:key.includes("BOTTOM")?1:.5;
const drawn=new Map();
function drawAlert(a){
    const s=layout[a.kind],move=a.moves.findLast(m=>m.time<=t);
    if(!move)return;
    const line=a.lines.findLast(e=>e[0]<=t);
    const sample=a.progress.findLast(e=>e[0]<=t);
    const progress=sample&&sample[2]>0?Math.max(0,Math.min(1,(t-sample[1])/sample[2])):0;
    const glow=a.glow!=null&&a.glow<=t;
    const cached=drawn.get(a);
    if(cached&&cached.line===line&&cached.move===move&&cached.glow===glow){
        if(cached.update)cached.update(progress);
        return;
    }
    const item=node("div","alert "+a.kind);
    const record={item,line,move,glow};
    drawn.set(a,record);
    const width=a.kind==="Text"?300:s.Size||s.Width,height=a.kind==="Text"?s.FontSize:s.Size||s.Height;
    const x=screenWidth*ax(s.relativeTo)+s.xOffset+300*(ax(move.relative)-ax(s.Anchor))+move.x-width*ax(move.anchor);
    const y=screenHeight*ay(s.relativeTo)-s.yOffset+20*(ay(move.relative)-ay(s.Anchor))-move.y-height*ay(move.anchor);
    Object.assign(item.style,{width:width+"px",height:height+"px",left:x+"px",top:y+"px",fontFamily:fonts.get(s.Font)||fonts.get("Expressway"),
        fontSize:s.FontSize+"px",color:color(a.color||s.textColors)});
    const flags=s.FontFlags||"OUTLINE";
    const outline=flags.includes("THICKOUTLINE")?" thick":flags.includes("OUTLINE")?" outline":"";
    const caption=node("span","caption"+outline);
    formatted(caption,line[1]);
    if(a.kind==="Text"){
        if(s.CenterAligned)Object.assign(caption.style,{left:"50%",transform:"translateX(-50%)"});
    }else if(a.kind==="Circle"){
        const ring=node("div","fill"),ink=color(a.fill||s.ringColors);
        const bg=(a.background??s.showBackground)?"rgba(0,0,0,.85)":"transparent";
        const thickness=Number(s.Texture.match(/(\d+)px/)?.[1]||5);
        ring.style.maskImage="radial-gradient(closest-side,transparent "+(100-2*thickness)+"%,black "+(101-2*thickness)+"%,black 99%,transparent 100%)";
        record.update=f=>ring.style.background="conic-gradient("+bg+" "+100*f+"%,"+ink+" 0)";
        item.append(ring);
        const pos=s.TextPosition.toUpperCase();
        Object.assign(caption.style,{left:width*ax(pos)+s.xTextOffset+"px",top:height*ay(pos)-s.yTextOffset+"px",
            transform:"translate("+100*(ax(pos)-1)+"%,"+100*(ay(pos)-1)+"%)"});
    }else{
        const bar=a.kind==="Bar",img=icon(a.spell,false,bar?0:s.Zoom);
        const timer=node("span","timer"+outline);
        formatted(timer,line[2]);
        timer.style.fontSize=s.TimerFontSize+"px";
        item.style.boxShadow="inset 0 0 0 1px "+color(s.borderColors);
        if(bar){
            const fill=node("div","fill");
            item.style.backgroundColor=color(s.backgroundColors);
            fill.style.backgroundColor=color(a.fill||s.barColors);
            if(s.Texture==="Atrocity"&&media.bar){
                fill.style.backgroundImage="url("+media.bar+")";
                fill.style.backgroundBlendMode="multiply";
            }
            item.append(fill);
            const ticks=a.ticks.map(tick=>{
                const marker=node("span","barTick");
                Object.assign(marker.style,{position:"absolute",left:tick.x+"px",width:tick.width+"px",
                    height:tick.height+"px",backgroundColor:color(tick.color)});
                item.append(marker);
                return {marker,tick};
            });
            record.update=f=>{
                fill.style.width=f*100+"%";
                for(const {marker,tick} of ticks)marker.hidden=t<tick.time||t>=tick.hide;
            };
            if(img)Object.assign(img.style,{width:height+"px",height:height+"px",left:(s.xIcon-height)+"px",top:-s.yIcon+"px"});
            caption.style.left=(s.xTextOffset+s.xIcon)+"px";
            caption.style.transform="translateY("+(-s.yTextOffset-s.yIcon)+"px)";
            timer.style.right=-s.xTimer+"px";
            timer.style.transform="translateY("+(-s.yTimer)+"px)";
        }else{
            caption.style.left=((s.RightAlignedText?0:width)+s.xTextOffset)+"px";
            caption.style.transform="translate("+(s.RightAlignedText?-100:0)+"%,"+(-s.yTextOffset)+"px)";
            Object.assign(timer.style,{left:(width/2+s.xTimer)+"px",transform:"translate(-50%,"+(-s.yTimer)+"px)",color:line[3]?"red":"yellow"});
            if(img&&sample&&sample[2]>0){
                const swipe=node("div","fill");
                record.update=f=>swipe.style.background="conic-gradient(rgba(0,0,0,.65) "+f*100+"%, transparent 0)";
                img.append(swipe);
            }
            if(glow)item.style.boxShadow="0 0 12px 3px gold";
        }
        if(img)item.append(img);
        item.append(timer);
    }
    item.append(caption);
    if(record.update)record.update(progress);
    if(cached)cached.item.replaceWith(item);else $("live").append(item);
}
