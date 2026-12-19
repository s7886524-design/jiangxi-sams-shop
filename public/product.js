const API="https://jiangxi-sams-shop-api.s7886524.workers.dev/api";
const $=s=>document.querySelector(s);let product=null,quantity=1;
const yuan=n=>"¥"+Number(n||0).toFixed(2);
function esc(s){return String(s??"").replace(/[&<>"']/g,c=>({"&":"&amp;","<":"&lt;",">":"&gt;",'"':"&quot;","'":"&#39;"}[c]));}
function cartCount(){const cart=JSON.parse(sessionStorage.getItem("jx-cart")||"{}");return Object.values(cart).reduce((a,b)=>a+Number(b||0),0);}
function syncCart(){const n=cartCount();$("#detailCartCount").textContent=n;$("#detailCartText").textContent=n+" 件商品";}
function toast(s){let t=document.createElement("div");t.className="toast show";t.textContent=s;document.body.append(t);setTimeout(()=>t.remove(),2100);}
function add(){if(!product)return;const cart=JSON.parse(sessionStorage.getItem("jx-cart")||"{}");cart[product.id]=(Number(cart[product.id])||0)+quantity;sessionStorage.setItem("jx-cart",JSON.stringify(cart));syncCart();toast("已加入购物袋");}
$("#qtyMinus").onclick=()=>{quantity=Math.max(1,quantity-1);$("#qtyValue").textContent=quantity;};
$("#qtyPlus").onclick=()=>{quantity=Math.min(99,quantity+1);$("#qtyValue").textContent=quantity;};
$("#detailAdd").onclick=add;
async function init(){const id=new URLSearchParams(location.search).get("id");if(!id){$("#detailLoading").hidden=true;$("#detailError").hidden=false;return;}try{const r=await fetch(API+"/products",{cache:"no-store"});if(!r.ok)throw Error();const d=await r.json();product=(d.items||[]).find(x=>x.id===id);if(!product)throw Error();document.title=product.name+" · 江西山姆精选购";$("#crumbName").textContent=product.name;$("#detailName").textContent=product.name;$("#detailSubtitle").textContent=product.subtitle||"为日常生活认真挑选的常温好物";$("#detailPrice").textContent=yuan(product.price);$("#detailDescription").textContent=product.description||product.subtitle||"精选常温商品，适合日常家庭使用。商品信息以实际采购批次和包装标识为准。";$("#detailCategory").textContent=product.category||"精选好物";if(product.image_url){$("#detailImage").src=product.image_url;$("#detailImage").hidden=false;$("#detailPlaceholder").hidden=true;}else{$("#detailImage").hidden=true;$("#detailPlaceholder").hidden=false;}$("#detailLoading").hidden=true;$("#detailContent").hidden=false;syncCart();}catch(e){$("#detailLoading").hidden=true;$("#detailError").hidden=false;}}
init();