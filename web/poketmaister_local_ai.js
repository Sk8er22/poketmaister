(()=>{var ft=()=>{};var pt=function(e){let t=[],n=0;for(let s=0;s<e.length;s++){let r=e.charCodeAt(s);r<128?t[n++]=r:r<2048?(t[n++]=r>>6|192,t[n++]=r&63|128):(r&64512)===55296&&s+1<e.length&&(e.charCodeAt(s+1)&64512)===56320?(r=65536+((r&1023)<<10)+(e.charCodeAt(++s)&1023),t[n++]=r>>18|240,t[n++]=r>>12&63|128,t[n++]=r>>6&63|128,t[n++]=r&63|128):(t[n++]=r>>12|224,t[n++]=r>>6&63|128,t[n++]=r&63|128)}return t},In=function(e){let t=[],n=0,s=0;for(;n<e.length;){let r=e[n++];if(r<128)t[s++]=String.fromCharCode(r);else if(r>191&&r<224){let i=e[n++];t[s++]=String.fromCharCode((r&31)<<6|i&63)}else if(r>239&&r<365){let i=e[n++],o=e[n++],a=e[n++],c=((r&7)<<18|(i&63)<<12|(o&63)<<6|a&63)-65536;t[s++]=String.fromCharCode(55296+(c>>10)),t[s++]=String.fromCharCode(56320+(c&1023))}else{let i=e[n++],o=e[n++];t[s++]=String.fromCharCode((r&15)<<12|(i&63)<<6|o&63)}}return t.join("")},te={byteToCharMap_:null,charToByteMap_:null,byteToCharMapWebSafe_:null,charToByteMapWebSafe_:null,ENCODED_VALS_BASE:"ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789",get ENCODED_VALS(){return this.ENCODED_VALS_BASE+"+/="},get ENCODED_VALS_WEBSAFE(){return this.ENCODED_VALS_BASE+"-_."},HAS_NATIVE_SUPPORT:typeof atob=="function",encodeByteArray(e,t){if(!Array.isArray(e))throw Error("encodeByteArray takes an array as a parameter");this.init_();let n=t?this.byteToCharMapWebSafe_:this.byteToCharMap_,s=[];for(let r=0;r<e.length;r+=3){let i=e[r],o=r+1<e.length,a=o?e[r+1]:0,c=r+2<e.length,l=c?e[r+2]:0,h=i>>2,p=(i&3)<<4|a>>4,m=(a&15)<<2|l>>6,B=l&63;c||(B=64,o||(m=64)),s.push(n[h],n[p],n[m],n[B])}return s.join("")},encodeString(e,t){return this.HAS_NATIVE_SUPPORT&&!t?btoa(e):this.encodeByteArray(pt(e),t)},decodeString(e,t){return this.HAS_NATIVE_SUPPORT&&!t?atob(e):In(this.decodeStringToByteArray(e,t))},decodeStringToByteArray(e,t){this.init_();let n=t?this.charToByteMapWebSafe_:this.charToByteMap_,s=[];for(let r=0;r<e.length;){let i=n[e.charAt(r++)],a=r<e.length?n[e.charAt(r)]:0;++r;let l=r<e.length?n[e.charAt(r)]:64;++r;let p=r<e.length?n[e.charAt(r)]:64;if(++r,i==null||a==null||l==null||p==null)throw new _e;let m=i<<2|a>>4;if(s.push(m),l!==64){let B=a<<4&240|l>>2;if(s.push(B),p!==64){let ee=l<<6&192|p;s.push(ee)}}}return s},init_(){if(!this.byteToCharMap_){this.byteToCharMap_={},this.charToByteMap_={},this.byteToCharMapWebSafe_={},this.charToByteMapWebSafe_={};for(let e=0;e<this.ENCODED_VALS.length;e++)this.byteToCharMap_[e]=this.ENCODED_VALS.charAt(e),this.charToByteMap_[this.byteToCharMap_[e]]=e,this.byteToCharMapWebSafe_[e]=this.ENCODED_VALS_WEBSAFE.charAt(e),this.charToByteMapWebSafe_[this.byteToCharMapWebSafe_[e]]=e,e>=this.ENCODED_VALS_BASE.length&&(this.charToByteMap_[this.ENCODED_VALS_WEBSAFE.charAt(e)]=e,this.charToByteMapWebSafe_[this.ENCODED_VALS.charAt(e)]=e)}}},_e=class extends Error{constructor(){super(...arguments),this.name="DecodeBase64StringError"}},On=function(e){let t=pt(e);return te.encodeByteArray(t,!0)},ye=function(e){return On(e).replace(/\./g,"")},gt=function(e){try{return te.decodeString(e,!0)}catch(t){console.error("base64Decode failed: ",t)}return null};function M(e){return mt(void 0,e)}function mt(e,t){if(!(t instanceof Object))return t;switch(t.constructor){case Date:let n=t;return new Date(n.getTime());case Object:e===void 0&&(e={});break;case Array:e=[];break;default:return t}for(let n in t)!t.hasOwnProperty(n)||!Rn(n)||(e[n]=mt(e[n],t[n]));return e}function Rn(e){return e!=="__proto__"}function Y(){if(typeof self<"u")return self;if(typeof window<"u")return window;if(typeof global<"u")return global;throw new Error("Unable to locate global object.")}var Dn=()=>Y().__FIREBASE_DEFAULTS__,vn=()=>{if(typeof process>"u"||typeof process.env>"u")return;let e=process.env.__FIREBASE_DEFAULTS__;if(e)return JSON.parse(e)},kn=()=>{if(typeof document>"u")return;let e;try{e=document.cookie.match(/__FIREBASE_DEFAULTS__=([^;]+)/)}catch{return}let t=e&&gt(e[1]);return t&&JSON.parse(t)},Nn=()=>{try{return ft()||Dn()||vn()||kn()}catch(e){console.info(`Unable to get __FIREBASE_DEFAULTS__ due to: ${e}`);return}};var we=()=>Nn()?.config;var C=class{constructor(){this.reject=()=>{},this.resolve=()=>{},this.promise=new Promise((t,n)=>{this.resolve=t,this.reject=n})}wrapCallback(t){return(n,s)=>{n?this.reject(n):this.resolve(s),typeof t=="function"&&(this.promise.catch(()=>{}),t.length===1?t(n):t(n,s))}}};function q(){try{return typeof indexedDB=="object"}catch{return!1}}function Et(){return new Promise((e,t)=>{try{let n=!0,s="validate-browser-context-for-indexeddb-analytics-module",r=self.indexedDB.open(s);r.onsuccess=()=>{r.result.close(),n||self.indexedDB.deleteDatabase(s),e(!0)},r.onupgradeneeded=()=>{n=!1},r.onerror=()=>{t(r.error?.message||"")}}catch(n){t(n)}})}var Ln="FirebaseError",k=class e extends Error{constructor(t,n,s){super(n),this.code=t,this.customData=s,this.name=Ln,Object.setPrototypeOf(this,e.prototype),Error.captureStackTrace&&Error.captureStackTrace(this,H.prototype.create)}},H=class{constructor(t,n,s){this.service=t,this.serviceName=n,this.errors=s}create(t,...n){let s=n[0]||{},r=`${this.service}/${t}`,i=this.errors[t],o=i?Pn(i,s):"Error",a=`${this.serviceName}: ${o} (${r}).`;return new k(r,a,s)}};function Pn(e,t){try{let n=0,s="";for(;n<e.length;){let r=e.indexOf("{$",n);if(r===-1){s+=e.substring(n);break}let i=e.indexOf("}",r+2);if(i===-1){s+=e.substring(n);break}let o=e.substring(r+2,i),a=t[o];s+=e.substring(n,r)+(a!=null?String(a):`<${o}?>`),n=i+1}return s}catch{return e}}function ne(e,t){if(e===t)return!0;let n=Object.keys(e),s=Object.keys(t);for(let r of n){if(!s.includes(r))return!1;let i=e[r],o=t[r];if(ht(i)&&ht(o)){if(!ne(i,o))return!1}else if(i!==o)return!1}for(let r of s)if(!n.includes(r))return!1;return!0}function ht(e){return e!==null&&typeof e=="object"}var Mn=1e3,xn=2,Un=14400*1e3,Fn=.5;function bt(e,t=Mn,n=xn){let s=t*Math.pow(n,e),r=Math.round(Fn*s*(Math.random()-.5)*2);return Math.min(Un,s+r)}function se(e){return e&&e._delegate?e._delegate:e}var A=class{constructor(t,n,s){this.name=t,this.instanceFactory=n,this.type=s,this.multipleInstances=!1,this.serviceProps={},this.instantiationMode="LAZY",this.onInstanceCreated=null}setInstantiationMode(t){return this.instantiationMode=t,this}setMultipleInstances(t){return this.multipleInstances=t,this}setServiceProps(t){return this.serviceProps=t,this}setInstanceCreatedCallback(t){return this.onInstanceCreated=t,this}};var G="[DEFAULT]";var Se=class{constructor(t,n){this.name=t,this.container=n,this.component=null,this.instances=new Map,this.instancesDeferred=new Map,this.instancesOptions=new Map,this.onInitCallbacks=new Map}get(t){let n=this.normalizeInstanceIdentifier(t);if(!this.instancesDeferred.has(n)){let s=new C;if(this.instancesDeferred.set(n,s),this.isInitialized(n)||this.shouldAutoInitialize())try{let r=this.getOrInitializeService({instanceIdentifier:n});r&&s.resolve(r)}catch{}}return this.instancesDeferred.get(n).promise}getImmediate(t){let n=this.normalizeInstanceIdentifier(t?.identifier),s=t?.optional??!1;if(this.isInitialized(n)||this.shouldAutoInitialize())try{return this.getOrInitializeService({instanceIdentifier:n})}catch(r){if(s)return null;throw r}else{if(s)return null;throw Error(`Service ${this.name} is not available`)}}getComponent(){return this.component}setComponent(t){if(t.name!==this.name)throw Error(`Mismatching Component ${t.name} for Provider ${this.name}.`);if(this.component)throw Error(`Component for ${this.name} has already been provided`);if(this.component=t,!!this.shouldAutoInitialize()){if(Bn(t))try{this.getOrInitializeService({instanceIdentifier:G})}catch{}for(let[n,s]of this.instancesDeferred.entries()){let r=this.normalizeInstanceIdentifier(n);try{let i=this.getOrInitializeService({instanceIdentifier:r});s.resolve(i)}catch{}}}}clearInstance(t=G){this.instancesDeferred.delete(t),this.instancesOptions.delete(t),this.instances.delete(t)}async delete(){let t=Array.from(this.instances.values());await Promise.all([...t.filter(n=>"INTERNAL"in n).map(n=>n.INTERNAL.delete()),...t.filter(n=>"_delete"in n).map(n=>n._delete())])}isComponentSet(){return this.component!=null}isInitialized(t=G){return this.instances.has(t)}getOptions(t=G){return this.instancesOptions.get(t)||{}}initialize(t={}){let{options:n={}}=t,s=this.normalizeInstanceIdentifier(t.instanceIdentifier);if(this.isInitialized(s))throw Error(`${this.name}(${s}) has already been initialized`);if(!this.isComponentSet())throw Error(`Component ${this.name} has not been registered yet`);let r=this.getOrInitializeService({instanceIdentifier:s,options:n});for(let[i,o]of this.instancesDeferred.entries()){let a=this.normalizeInstanceIdentifier(i);s===a&&o.resolve(r)}return r}onInit(t,n){let s=this.normalizeInstanceIdentifier(n),r=this.onInitCallbacks.get(s)??new Set;r.add(t),this.onInitCallbacks.set(s,r);let i=this.instances.get(s);return i&&t(i,s),()=>{r.delete(t)}}invokeOnInitCallbacks(t,n){let s=this.onInitCallbacks.get(n);if(s)for(let r of s)try{r(t,n)}catch{}}getOrInitializeService({instanceIdentifier:t,options:n={}}){let s=this.instances.get(t);if(!s&&this.component&&(s=this.component.instanceFactory(this.container,{instanceIdentifier:$n(t),options:n}),this.instances.set(t,s),this.instancesOptions.set(t,n),this.invokeOnInitCallbacks(s,t),this.component.onInstanceCreated))try{this.component.onInstanceCreated(this.container,t,s)}catch{}return s||null}normalizeInstanceIdentifier(t=G){return this.component?this.component.multipleInstances?t:G:t}shouldAutoInitialize(){return!!this.component&&this.component.instantiationMode!=="EXPLICIT"}};function $n(e){return e===G?void 0:e}function Bn(e){return e.instantiationMode==="EAGER"}var re=class{constructor(t){this.name=t,this.providers=new Map}addComponent(t){let n=this.getProvider(t.name);if(n.isComponentSet())throw new Error(`Component ${t.name} has already been registered with ${this.name}`);n.setComponent(t)}addOrOverwriteComponent(t){this.getProvider(t.name).isComponentSet()&&this.providers.delete(t.name),this.addComponent(t)}getProvider(t){if(this.providers.has(t))return this.providers.get(t);let n=new Se(t,this);return this.providers.set(t,n),n}getProviders(){return Array.from(this.providers.values())}};var Hn=[],g;(function(e){e[e.DEBUG=0]="DEBUG",e[e.VERBOSE=1]="VERBOSE",e[e.INFO=2]="INFO",e[e.WARN=3]="WARN",e[e.ERROR=4]="ERROR",e[e.SILENT=5]="SILENT"})(g||(g={}));var Gn={debug:g.DEBUG,verbose:g.VERBOSE,info:g.INFO,warn:g.WARN,error:g.ERROR,silent:g.SILENT},Vn=g.INFO,jn={[g.DEBUG]:"log",[g.VERBOSE]:"log",[g.INFO]:"info",[g.WARN]:"warn",[g.ERROR]:"error"},Wn=(e,t,...n)=>{if(t<e.logLevel)return;let s=new Date().toISOString(),r=jn[t];if(r)console[r](`[${s}]  ${e.name}:`,...n);else throw new Error(`Attempted to log a message with an invalid logType (value: ${t})`)},x=class{constructor(t){this.name=t,this._logLevel=Vn,this._logHandler=Wn,this._userLogHandler=null,Hn.push(this)}get logLevel(){return this._logLevel}set logLevel(t){if(!(t in g))throw new TypeError(`Invalid value "${t}" assigned to \`logLevel\``);this._logLevel=t}setLogLevel(t){this._logLevel=typeof t=="string"?Gn[t]:t}get logHandler(){return this._logHandler}set logHandler(t){if(typeof t!="function")throw new TypeError("Value assigned to `logHandler` must be a function");this._logHandler=t}get userLogHandler(){return this._userLogHandler}set userLogHandler(t){this._userLogHandler=t}debug(...t){this._userLogHandler&&this._userLogHandler(this,g.DEBUG,...t),this._logHandler(this,g.DEBUG,...t)}log(...t){this._userLogHandler&&this._userLogHandler(this,g.VERBOSE,...t),this._logHandler(this,g.VERBOSE,...t)}info(...t){this._userLogHandler&&this._userLogHandler(this,g.INFO,...t),this._logHandler(this,g.INFO,...t)}warn(...t){this._userLogHandler&&this._userLogHandler(this,g.WARN,...t),this._logHandler(this,g.WARN,...t)}error(...t){this._userLogHandler&&this._userLogHandler(this,g.ERROR,...t),this._logHandler(this,g.ERROR,...t)}};var zn=(e,t)=>t.some(n=>e instanceof n),_t,yt;function Kn(){return _t||(_t=[IDBDatabase,IDBObjectStore,IDBIndex,IDBCursor,IDBTransaction])}function Yn(){return yt||(yt=[IDBCursor.prototype.advance,IDBCursor.prototype.continue,IDBCursor.prototype.continuePrimaryKey])}var wt=new WeakMap,Te=new WeakMap,St=new WeakMap,Ae=new WeakMap,Ie=new WeakMap;function qn(e){let t=new Promise((n,s)=>{let r=()=>{e.removeEventListener("success",i),e.removeEventListener("error",o)},i=()=>{n(I(e.result)),r()},o=()=>{s(e.error),r()};e.addEventListener("success",i),e.addEventListener("error",o)});return t.then(n=>{n instanceof IDBCursor&&wt.set(n,e)}).catch(()=>{}),Ie.set(t,e),t}function Jn(e){if(Te.has(e))return;let t=new Promise((n,s)=>{let r=()=>{e.removeEventListener("complete",i),e.removeEventListener("error",o),e.removeEventListener("abort",o)},i=()=>{n(),r()},o=()=>{s(e.error||new DOMException("AbortError","AbortError")),r()};e.addEventListener("complete",i),e.addEventListener("error",o),e.addEventListener("abort",o)});Te.set(e,t)}var Ce={get(e,t,n){if(e instanceof IDBTransaction){if(t==="done")return Te.get(e);if(t==="objectStoreNames")return e.objectStoreNames||St.get(e);if(t==="store")return n.objectStoreNames[1]?void 0:n.objectStore(n.objectStoreNames[0])}return I(e[t])},set(e,t,n){return e[t]=n,!0},has(e,t){return e instanceof IDBTransaction&&(t==="done"||t==="store")?!0:t in e}};function At(e){Ce=e(Ce)}function Xn(e){return e===IDBDatabase.prototype.transaction&&!("objectStoreNames"in IDBTransaction.prototype)?function(t,...n){let s=e.call(ie(this),t,...n);return St.set(s,t.sort?t.sort():[t]),I(s)}:Yn().includes(e)?function(...t){return e.apply(ie(this),t),I(wt.get(this))}:function(...t){return I(e.apply(ie(this),t))}}function Qn(e){return typeof e=="function"?Xn(e):(e instanceof IDBTransaction&&Jn(e),zn(e,Kn())?new Proxy(e,Ce):e)}function I(e){if(e instanceof IDBRequest)return qn(e);if(Ae.has(e))return Ae.get(e);let t=Qn(e);return t!==e&&(Ae.set(e,t),Ie.set(t,e)),t}var ie=e=>Ie.get(e);function Ct(e,t,{blocked:n,upgrade:s,blocking:r,terminated:i}={}){let o=indexedDB.open(e,t),a=I(o);return s&&o.addEventListener("upgradeneeded",c=>{s(I(o.result),c.oldVersion,c.newVersion,I(o.transaction),c)}),n&&o.addEventListener("blocked",c=>n(c.oldVersion,c.newVersion,c)),a.then(c=>{i&&c.addEventListener("close",()=>i()),r&&c.addEventListener("versionchange",l=>r(l.oldVersion,l.newVersion,l))}).catch(()=>{}),a}var Zn=["get","getKey","getAll","getAllKeys","count"],es=["put","add","delete","clear"],Oe=new Map;function Tt(e,t){if(!(e instanceof IDBDatabase&&!(t in e)&&typeof t=="string"))return;if(Oe.get(t))return Oe.get(t);let n=t.replace(/FromIndex$/,""),s=t!==n,r=es.includes(n);if(!(n in(s?IDBIndex:IDBObjectStore).prototype)||!(r||Zn.includes(n)))return;let i=async function(o,...a){let c=this.transaction(o,r?"readwrite":"readonly"),l=c.store;return s&&(l=l.index(a.shift())),(await Promise.all([l[n](...a),r&&c.done]))[0]};return Oe.set(t,i),i}At(e=>({...e,get:(t,n,s)=>Tt(t,n)||e.get(t,n,s),has:(t,n)=>!!Tt(t,n)||e.has(t,n)}));var De=class{constructor(t){this.container=t}getPlatformInfoString(){return this.container.getProviders().map(n=>{if(ts(n)){let s=n.getImmediate();return`${s.library}/${s.version}`}else return null}).filter(n=>n).join(" ")}};function ts(e){return e.getComponent()?.type==="VERSION"}var ve="@firebase/app",It="0.16.7";var O=new x("@firebase/app"),ns="@firebase/app-compat",ss="@firebase/analytics-compat",rs="@firebase/analytics",is="@firebase/app-check-compat",os="@firebase/app-check",as="@firebase/auth",cs="@firebase/auth-compat",ls="@firebase/crashlytics",us="@firebase/database",ds="@firebase/data-connect",fs="@firebase/database-compat",hs="@firebase/functions",ps="@firebase/functions-compat",gs="@firebase/installations",ms="@firebase/installations-compat",Es="@firebase/messaging",bs="@firebase/messaging-compat",_s="@firebase/performance",ys="@firebase/performance-compat",ws="@firebase/remote-config",Ss="@firebase/remote-config-compat",As="@firebase/storage",Ts="@firebase/storage-compat",Cs="@firebase/firestore",Is="@firebase/ai",Os="@firebase/firestore-compat",Rs="firebase";var ke="[DEFAULT]",Ds={[ve]:"fire-core",[ns]:"fire-core-compat",[rs]:"fire-analytics",[ss]:"fire-analytics-compat",[os]:"fire-app-check",[is]:"fire-app-check-compat",[as]:"fire-auth",[cs]:"fire-auth-compat",[ls]:"fire-cls",[us]:"fire-rtdb",[ds]:"fire-data-connect",[fs]:"fire-rtdb-compat",[hs]:"fire-fn",[ps]:"fire-fn-compat",[gs]:"fire-iid",[ms]:"fire-iid-compat",[Es]:"fire-fcm",[bs]:"fire-fcm-compat",[_s]:"fire-perf",[ys]:"fire-perf-compat",[ws]:"fire-rc",[Ss]:"fire-rc-compat",[As]:"fire-gcs",[Ts]:"fire-gcs-compat",[Cs]:"fire-fst",[Os]:"fire-fst-compat",[Is]:"fire-vertex","fire-js":"fire-js",[Rs]:"fire-js-all"};var ae=new Map,vs=new Map,Ne=new Map;function Ot(e,t){try{e.container.addComponent(t)}catch(n){O.debug(`Component ${t.name} failed to register with FirebaseApp ${e.name}`,n)}}function F(e){let t=e.name;if(Ne.has(t))return O.debug(`There were multiple attempts to register component ${t}.`),!1;Ne.set(t,e);for(let n of ae.values())Ot(n,e);for(let n of vs.values())Ot(n,e);return!0}function X(e,t){let n=e.container.getProvider("heartbeat").getImmediate({optional:!0});return n&&n.triggerHeartbeat(),e.container.getProvider(t)}function kt(e){return e==null?!1:e.settings!==void 0}var ks={"no-app":"No Firebase App '{$appName}' has been created - call initializeApp() first","bad-app-name":"Illegal App name: '{$appName}'","duplicate-app":"Firebase App named '{$appName}' already exists with different {$mismatchedParam}. Existing: '{$oldValue}'. New: '{$newValue}'.","app-deleted":"Firebase App named '{$appName}' already deleted","server-app-deleted":"Firebase Server App has been deleted","no-options":"Need to provide options, when not being deployed to hosting via source.","invalid-app-argument":"firebase.{$appName}() takes either no argument or a Firebase App instance.","invalid-log-argument":"First argument to `onLog` must be null or a function.","idb-open":"Error thrown when opening IndexedDB. Original error: {$originalErrorMessage}.","idb-get":"Error thrown when reading from IndexedDB. Original error: {$originalErrorMessage}.","idb-set":"Error thrown when writing to IndexedDB. Original error: {$originalErrorMessage}.","idb-delete":"Error thrown when deleting from IndexedDB. Original error: {$originalErrorMessage}.","finalization-registry-not-supported":"FirebaseServerApp deleteOnDeref field defined but the JS runtime does not support FinalizationRegistry.","invalid-server-app-environment":"FirebaseServerApp is not for use in browser environments."},N=new H("app","Firebase",ks);var Le=class{constructor(t,n,s){this._isDeleted=!1,this._options={...t},this._config={...n},this._name=n.name,this._automaticDataCollectionEnabled=n.automaticDataCollectionEnabled,this._container=s,this.container.addComponent(new A("app",()=>this,"PUBLIC"))}get automaticDataCollectionEnabled(){return this.checkDestroyed(),this._automaticDataCollectionEnabled}set automaticDataCollectionEnabled(t){this.checkDestroyed(),this._automaticDataCollectionEnabled=t}get name(){return this.checkDestroyed(),this._name}get options(){return this.checkDestroyed(),this._options}get config(){return this.checkDestroyed(),this._config}get container(){return this._container}get isDeleted(){return this._isDeleted}set isDeleted(t){this._isDeleted=t}checkDestroyed(){if(this.isDeleted)throw N.create("app-deleted",{appName:this._name})}};function Ue(e,t={}){let n=e;typeof t!="object"&&(t={name:t});let s={name:ke,automaticDataCollectionEnabled:!0,...t},r=s.name;if(typeof r!="string"||!r)throw N.create("bad-app-name",{appName:String(r)});if(n||(n=we()),!n)throw N.create("no-options");let i=ae.get(r);if(i)if(ne(n,i.options)){if(ne(s,i.config))return i;throw N.create("duplicate-app",{appName:r,mismatchedParam:"config",oldValue:JSON.stringify(i.config),newValue:JSON.stringify(s)})}else throw N.create("duplicate-app",{appName:r,mismatchedParam:"options",oldValue:JSON.stringify(i.options),newValue:JSON.stringify(n)});let o=new re(r);for(let c of Ne.values())o.addComponent(c);let a=new Le(n,s,o);return ae.set(r,a),a}function ce(e=ke){let t=ae.get(e);if(!t&&e===ke&&we())return Ue();if(!t)throw N.create("no-app",{appName:e});return t}function U(e,t,n){let s=Ds[e]??e;n&&(s+=`-${n}`);let r=s.match(/\s|\//),i=t.match(/\s|\//);if(r||i){let o=[`Unable to register library "${s}" with version "${t}":`];r&&o.push(`library name "${s}" contains illegal characters (whitespace or "/")`),r&&i&&o.push("and"),i&&o.push(`version name "${t}" contains illegal characters (whitespace or "/")`),O.warn(o.join(" "));return}F(new A(`${s}-version`,()=>({library:s,version:t}),"VERSION"))}var Ns="firebase-heartbeat-database",Ls=1,J="firebase-heartbeat-store",Re=null;function Nt(){return Re||(Re=Ct(Ns,Ls,{upgrade:(e,t)=>{switch(t){case 0:try{e.createObjectStore(J)}catch(n){console.warn(n)}}}}).catch(e=>{throw N.create("idb-open",{originalErrorMessage:e.message})})),Re}async function Ps(e){try{let n=(await Nt()).transaction(J),s=await n.objectStore(J).get(Lt(e));return await n.done,s}catch(t){if(t instanceof k)O.warn(t.message);else{let n=N.create("idb-get",{originalErrorMessage:t?.message});O.warn(n.message)}}}async function Rt(e,t){try{let s=(await Nt()).transaction(J,"readwrite");await s.objectStore(J).put(t,Lt(e)),await s.done}catch(n){if(n instanceof k)O.warn(n.message);else{let s=N.create("idb-set",{originalErrorMessage:n?.message});O.warn(s.message)}}}function Lt(e){return`${e.name}!${e.options.appId}`}var Ms=1024,xs=30,Pe=class{constructor(t){this.container=t,this._heartbeatsCache=null;let n=this.container.getProvider("app").getImmediate();this._storage=new Me(n),this._heartbeatsCachePromise=this._storage.read().then(s=>(this._heartbeatsCache=s,s))}async triggerHeartbeat(){try{let n=this.container.getProvider("platform-logger").getImmediate().getPlatformInfoString(),s=Dt();if(this._heartbeatsCache?.heartbeats==null&&(this._heartbeatsCache=await this._heartbeatsCachePromise,this._heartbeatsCache?.heartbeats==null)||this._heartbeatsCache.lastSentHeartbeatDate===s||this._heartbeatsCache.heartbeats.some(r=>r.date===s))return;if(this._heartbeatsCache.heartbeats.push({date:s,agent:n}),this._heartbeatsCache.heartbeats.length>xs){let r=Fs(this._heartbeatsCache.heartbeats);this._heartbeatsCache.heartbeats.splice(r,1)}return this._storage.overwrite(this._heartbeatsCache)}catch(t){O.warn(t)}}async getHeartbeatsHeader(){try{if(this._heartbeatsCache===null&&await this._heartbeatsCachePromise,this._heartbeatsCache?.heartbeats==null||this._heartbeatsCache.heartbeats.length===0)return"";let t=Dt(),{heartbeatsToSend:n,unsentEntries:s}=Us(this._heartbeatsCache.heartbeats),r=ye(JSON.stringify({version:2,heartbeats:n}));return this._heartbeatsCache.lastSentHeartbeatDate=t,s.length>0?(this._heartbeatsCache.heartbeats=s,await this._storage.overwrite(this._heartbeatsCache)):(this._heartbeatsCache.heartbeats=[],this._storage.overwrite(this._heartbeatsCache)),r}catch(t){return O.warn(t),""}}};function Dt(){return new Date().toISOString().substring(0,10)}function Us(e,t=Ms){let n=[],s=e.slice();for(let r of e){let i=n.find(o=>o.agent===r.agent);if(i){if(i.dates.push(r.date),vt(n)>t){i.dates.pop();break}}else if(n.push({agent:r.agent,dates:[r.date]}),vt(n)>t){n.pop();break}s=s.slice(1)}return{heartbeatsToSend:n,unsentEntries:s}}var Me=class{constructor(t){this.app=t,this._canUseIndexedDBPromise=this.runIndexedDBEnvironmentCheck()}async runIndexedDBEnvironmentCheck(){return q()?Et().then(()=>!0).catch(()=>!1):!1}async read(){if(await this._canUseIndexedDBPromise){let n=await Ps(this.app);return n?.heartbeats?n:{heartbeats:[]}}else return{heartbeats:[]}}async overwrite(t){if(await this._canUseIndexedDBPromise){let s=await this.read();return Rt(this.app,{lastSentHeartbeatDate:t.lastSentHeartbeatDate??s.lastSentHeartbeatDate,heartbeats:t.heartbeats})}else return}async add(t){if(await this._canUseIndexedDBPromise){let s=await this.read();return Rt(this.app,{lastSentHeartbeatDate:t.lastSentHeartbeatDate??s.lastSentHeartbeatDate,heartbeats:[...s.heartbeats,...t.heartbeats]})}else return}};function vt(e){return ye(JSON.stringify({version:2,heartbeats:e})).length}function Fs(e){if(e.length===0)return-1;let t=0,n=e[0].date;for(let s=1;s<e.length;s++)e[s].date<n&&(n=e[s].date,t=s);return t}function $s(e){F(new A("platform-logger",t=>new De(t),"PRIVATE")),F(new A("heartbeat",t=>new Pe(t),"PRIVATE")),U(ve,It,e),U(ve,It,"esm2020"),U("fire-js","")}var xe="firebase-js-sdk-policy",Bs=["https://www.googletagmanager.com/gtag/js","https://apis.google.com/js/api.js","https://www.google.com/recaptcha/api.js","https://www.google.com/recaptcha/enterprise.js"],oe,Pt=!1;function Mt(e){if(!Bs.some(n=>e.startsWith(n)&&(e.length===n.length||e.charAt(n.length)==="?")))throw new TypeError(`Firebase: Refusing to load untrusted script URL: ${e}`);return e}function Hs(){if(oe===void 0){oe=null;let e=typeof window<"u"?window.trustedTypes:void 0;if(e?.createPolicy)try{oe=e.createPolicy(xe,{createScriptURL:Mt})}catch{Pt=!0}}return oe}function xt(e,t){Mt(t);let n=Hs();if(n){e.src=n.createScriptURL(t);return}try{e.src=t}catch(s){throw Pt&&O.error(`Unable to load ${t} because this page requires Trusted Types for scripts but does not allow the "${xe}" Trusted Types policy. To fix this, add "${xe}" to the trusted-types directive of the page's Content-Security-Policy.`),s}}$s("");var Be=new Map,Gt={activated:!1,tokenObservers:[]},Gs={initialized:!1,enabled:!1};function E(e){return Be.get(e)||{...Gt}}function Vs(e,t){return Be.set(e,t),Be.get(e)}function fe(){return Gs}var Vt="https://content-firebaseappcheck.googleapis.com/v1";var js="exchangeRecaptchaEnterpriseToken",Ws="exchangeDebugToken",Ut={RETRIAL_MIN_WAIT:30*1e3,RETRIAL_MAX_WAIT:960*1e3},zs=1440*60*1e3;var He=class{constructor(t,n,s,r,i){if(this.operation=t,this.retryPolicy=n,this.getWaitDuration=s,this.lowerBound=r,this.upperBound=i,this.pending=null,this.nextErrorWaitInterval=r,r>i)throw new Error("Proactive refresh lower bound greater than upper bound!")}start(){this.nextErrorWaitInterval=this.lowerBound,this.process(!0).catch(()=>{})}stop(){this.pending&&(this.pending.reject("cancelled"),this.pending=null)}isRunning(){return!!this.pending}async process(t){this.stop();try{this.pending=new C,this.pending.promise.catch(n=>{}),await Ks(this.getNextRun(t)),this.pending.resolve(),await this.pending.promise,this.pending=new C,this.pending.promise.catch(n=>{}),await this.operation(),this.pending.resolve(),await this.pending.promise,this.process(!0).catch(()=>{})}catch(n){this.retryPolicy(n)?this.process(!1).catch(()=>{}):this.stop()}}getNextRun(t){if(t)return this.nextErrorWaitInterval=this.lowerBound,this.getWaitDuration();{let n=this.nextErrorWaitInterval;return this.nextErrorWaitInterval*=2,this.nextErrorWaitInterval>this.upperBound&&(this.nextErrorWaitInterval=this.upperBound),n}}};function Ks(e){return new Promise(t=>{setTimeout(t,e)})}var Ys={"already-initialized":"You have already called initializeAppCheck() for FirebaseApp {$appName} with different options. To avoid this error, call initializeAppCheck() with the same options as when it was originally called. This will return the already initialized instance.","use-before-activation":"App Check is being used before initializeAppCheck() is called for FirebaseApp {$appName}. Call initializeAppCheck() before instantiating other Firebase services.","fetch-network-error":"Fetch failed to connect to a network. Check Internet connection. Original error: {$originalErrorMessage}.","fetch-parse-error":"Fetch client could not parse response. Original error: {$originalErrorMessage}.","fetch-status-error":"Fetch server returned an HTTP error status. HTTP status: {$httpStatus}.","storage-open":"Error thrown when opening storage. Original error: {$originalErrorMessage}.","storage-get":"Error thrown when reading from storage. Original error: {$originalErrorMessage}.","storage-set":"Error thrown when writing to storage. Original error: {$originalErrorMessage}.","recaptcha-error":"ReCAPTCHA error.","initial-throttle":"{$httpStatus} error. Attempts allowed again after {$time}",throttled:"Requests throttled due to previous {$httpStatus} error. Attempts allowed again after {$time}"},w=new H("appCheck","AppCheck",Ys);function Ft(e=!1){return e?self.grecaptcha?.enterprise:self.grecaptcha}function je(e){if(!E(e).activated)throw w.create("use-before-activation",{appName:e.name})}function jt(e){let t=Math.round(e/1e3),n=Math.floor(t/(3600*24)),s=Math.floor((t-n*3600*24)/3600),r=Math.floor((t-n*3600*24-s*3600)/60),i=t-n*3600*24-s*3600-r*60,o="";return n&&(o+=le(n)+"d:"),s&&(o+=le(s)+"h:"),o+=le(r)+"m:"+le(i)+"s",o}function le(e){return e===0?"00":e>=10?e.toString():"0"+e}async function We({url:e,body:t},n){let s={"Content-Type":"application/json"},r=n.getImmediate({optional:!0});if(r){let p=await r.getHeartbeatsHeader();p&&(s["X-Firebase-Client"]=p)}let i={method:"POST",body:JSON.stringify(t),headers:s},o;try{o=await fetch(e,i)}catch(p){throw w.create("fetch-network-error",{originalErrorMessage:p?.message})}if(o.status!==200)throw w.create("fetch-status-error",{httpStatus:o.status});let a;try{a=await o.json()}catch(p){throw w.create("fetch-parse-error",{originalErrorMessage:p?.message})}let c=a.ttl.match(/^([\d.]+)(s)$/);if(!c||!c[2]||isNaN(Number(c[1])))throw w.create("fetch-parse-error",{originalErrorMessage:`ttl field (timeToLive) is not in standard Protobuf Duration format: ${a.ttl}`});let l=Number(c[1])*1e3,h=Date.now();return{token:a.token,expireTimeMillis:h+l,issuedAtTimeMillis:h}}function qs(e,t){let{projectId:n,appId:s,apiKey:r}=e.options;return{url:`${Vt}/projects/${n}/apps/${s}:${js}?key=${r}`,body:{recaptcha_enterprise_token:t}}}function Wt(e,t){let{projectId:n,appId:s,apiKey:r}=e.options;return{url:`${Vt}/projects/${n}/apps/${s}:${Ws}?key=${r}`,body:{debug_token:t}}}var Js="firebase-app-check-database",Xs=1,Q="firebase-app-check-store",zt="debug-token",ue=null;function Kt(){return ue||(ue=new Promise((e,t)=>{try{let n=indexedDB.open(Js,Xs);n.onsuccess=s=>{e(s.target.result)},n.onerror=s=>{t(w.create("storage-open",{originalErrorMessage:s.target.error?.message}))},n.onupgradeneeded=s=>{let r=s.target.result;s.oldVersion===0&&r.createObjectStore(Q,{keyPath:"compositeKey"})}}catch(n){t(w.create("storage-open",{originalErrorMessage:n?.message}))}}),ue)}function Qs(e){return qt(Jt(e))}function Zs(e,t){return Yt(Jt(e),t)}function er(e){return Yt(zt,e)}function tr(){return qt(zt)}async function Yt(e,t){let s=(await Kt()).transaction(Q,"readwrite"),i=s.objectStore(Q).put({compositeKey:e,value:t});return new Promise((o,a)=>{i.onsuccess=c=>{o()},s.onerror=c=>{a(w.create("storage-set",{originalErrorMessage:c.target.error?.message}))}})}async function qt(e){let n=(await Kt()).transaction(Q,"readonly"),r=n.objectStore(Q).get(e);return new Promise((i,o)=>{r.onsuccess=a=>{let c=a.target.result;i(c?c.value:void 0)},n.onerror=a=>{o(w.create("storage-get",{originalErrorMessage:a.target.error?.message}))}})}function Jt(e){return`${e.options.appId}-${e.name}`}var $=new x("@firebase/app-check");async function nr(e){if(q()){let t;try{t=await Qs(e)}catch(n){$.warn(`Failed to read token from IndexedDB. Error: ${n}`)}return t}}function Fe(e,t){return q()?Zs(e,t).catch(n=>{$.warn(`Failed to write token to IndexedDB. Error: ${n}`)}):Promise.resolve()}async function sr(e){let t;try{t=await tr()}catch{}if(t)return t;{let n=crypto.randomUUID(),s=`To use this token for app debugging, register it with your project.

Firebase App Check debug token: ${n}

`,r=e?.options.appId,i=e?.options.projectId;return i&&r?s+=`You can do so in the Firebase Console:
https://console.firebase.google.com/project/${i}/appcheck/apps?selectedAppId=${r}

Or using the Firebase CLI:
firebase appcheck:debugtokens:create ${n} --project ${i} --app ${r}

`:s+=`You will need to add it to your app's App Check settings in the Firebase Console for it to work.

`,s+=`Note: To keep your project secure, please revoke and delete this token using the
Firebase Console or the CLI (\`firebase appcheck:debugtokens:delete\`) when you finish debugging.

Warning: This debug token is a secret and should not be shared or uploaded to source code.

Debug Token Guide: https://firebase.google.com/docs/app-check/web/debug-provider
Firebase CLI install instructions: https://firebase.google.com/docs/cli
`,console.log(s),er(n).catch(o=>$.warn(`Failed to persist debug token to IndexedDB. Error: ${o}`)),n}}function ze(){return fe().enabled}async function Ke(){let e=fe();if(e.enabled&&e.token)return e.token.promise;throw Error(`
            Can't get debug token in production mode.
        `)}function rr(e){let t=Y(),n=fe();if(n.initialized=!0,typeof t.FIREBASE_APPCHECK_DEBUG_TOKEN!="string"&&t.FIREBASE_APPCHECK_DEBUG_TOKEN!==!0)return;n.enabled=!0;let s=new C;n.token=s,typeof t.FIREBASE_APPCHECK_DEBUG_TOKEN=="string"?s.resolve(t.FIREBASE_APPCHECK_DEBUG_TOKEN):s.resolve(sr(e))}var ir={error:"UNKNOWN_ERROR"};function or(e){return te.encodeString(JSON.stringify(e),!1)}async function Ge(e,t=!1,n=!1){let s=e.app;je(s);let r=E(s),i=r.token,o;if(i&&!z(i)&&(r.token=void 0,i=void 0),!i){let l=await r.cachedTokenPromise;l&&(z(l)?i=l:await Fe(s,void 0))}if(!t&&i&&z(i))return{token:i.token};let a=!1;if(ze())try{let l=await Ke();r.exchangeTokenPromise||(r.exchangeTokenPromise=We(Wt(s,l),e.heartbeatServiceProvider).finally(()=>{r.exchangeTokenPromise=void 0}),a=!0);let h=await r.exchangeTokenPromise;return await Fe(s,h),r.token=h,{token:h.token}}catch(l){return l.code==="appCheck/throttled"||l.code==="appCheck/initial-throttle"?$.warn(l.message):n&&$.error(l),$e(l)}try{r.exchangeTokenPromise||(r.exchangeTokenPromise=r.provider.getToken().finally(()=>{r.exchangeTokenPromise=void 0}),a=!0),i=await E(s).exchangeTokenPromise}catch(l){l.code==="appCheck/throttled"||l.code==="appCheck/initial-throttle"?$.warn(l.message):n&&$.error(l),o=l}let c;return i?o?z(i)?c={token:i.token,internalError:o}:c=$e(o):(c={token:i.token},r.token=i,await Fe(s,i)):c=$e(o),a&&Zt(s,c),c}async function ar(e){let t=e.app;je(t);let{provider:n}=E(t);if(ze()){let s=await Ke(),r=Wt(t,s);r.body.limited_use=!0;let{token:i}=await We(r,e.heartbeatServiceProvider);return{token:i}}else{let{token:s}=await n.getToken(!0);return{token:s}}}function Xt(e,t,n,s){let{app:r}=e,i=E(r),o={next:n,error:s,type:t};if(i.tokenObservers=[...i.tokenObservers,o],i.token&&z(i.token)){let a=i.token;Promise.resolve().then(()=>{n({token:a.token}),$t(e)}).catch(()=>{})}i.cachedTokenPromise.then(()=>$t(e))}function Qt(e,t){let n=E(e),s=n.tokenObservers.filter(r=>r.next!==t);s.length===0&&n.tokenRefresher&&n.tokenRefresher.isRunning()&&n.tokenRefresher.stop(),n.tokenObservers=s}function $t(e){let{app:t}=e,n=E(t),s=n.tokenRefresher;s||(s=cr(e),n.tokenRefresher=s),!s.isRunning()&&n.isTokenAutoRefreshEnabled&&s.start()}function cr(e){let{app:t}=e;return new He(async()=>{let n=E(t),s;if(n.token?s=await Ge(e,!0):s=await Ge(e),s.error)throw s.error;if(s.internalError)throw s.internalError},()=>!0,()=>{let n=E(t);if(n.token){let s=n.token.issuedAtTimeMillis+(n.token.expireTimeMillis-n.token.issuedAtTimeMillis)*.5+3e5,r=n.token.expireTimeMillis-300*1e3;return s=Math.min(s,r),Math.max(0,s-Date.now())}else return 0},Ut.RETRIAL_MIN_WAIT,Ut.RETRIAL_MAX_WAIT)}function Zt(e,t){let n=E(e).tokenObservers;for(let s of n)try{s.type==="EXTERNAL"&&t.error!=null?s.error(t.error):s.next(t)}catch{}}function z(e){return e.expireTimeMillis-Date.now()>0}function $e(e){return{token:or(ir),error:e}}var Ve=class{constructor(t,n){this.app=t,this.heartbeatServiceProvider=n}_delete(){let{tokenObservers:t}=E(this.app);for(let n of t)Qt(this.app,n.next);return Promise.resolve()}};function lr(e,t){return new Ve(e,t)}function ur(e){return{getToken:t=>Ge(e,t),getLimitedUseToken:()=>ar(e),addTokenListener:t=>Xt(e,"INTERNAL",t),removeTokenListener:t=>Qt(e.app,t)}}var dr="@firebase/app-check",fr="0.13.2";var hr="https://www.google.com/recaptcha/enterprise.js";function pr(e,t){let n=new C,s=E(e);s.reCAPTCHAState={initialized:n};let r=gr(e),i=Ft(!0);return i?Bt(e,t,i,r,n):br(()=>{let o=Ft(!0);if(!o)throw new Error("no recaptcha");Bt(e,t,o,r,n)}),n.promise}function Bt(e,t,n,s,r){n.ready(()=>{Er(e,t,n,s),r.resolve(n)})}function gr(e){let t=`fire_app_check_${e.name}`,n=document.createElement("div");return n.id=t,n.style.display="none",document.body.appendChild(n),t}async function mr(e){je(e);let n=await E(e).reCAPTCHAState.initialized.promise;return new Promise((s,r)=>{let i=E(e).reCAPTCHAState;n.ready(()=>{s(n.execute(i.widgetId,{action:"fire_app_check"}))})})}function Er(e,t,n,s){let r=n.render(s,{sitekey:t,size:"invisible",callback:()=>{E(e).reCAPTCHAState.succeeded=!0},"error-callback":()=>{E(e).reCAPTCHAState.succeeded=!1}}),i=E(e);i.reCAPTCHAState={...i.reCAPTCHAState,widgetId:r}}function br(e){let t=document.createElement("script");xt(t,hr+"?render=explicit"),t.onload=e,document.head.appendChild(t)}var de=class e{constructor(t){this._siteKey=t,this._throttleData=null}async getToken(t=!1){yr(this._throttleData);let n=await mr(this._app).catch(r=>{throw w.create("recaptcha-error")});if(!E(this._app).reCAPTCHAState?.succeeded)throw w.create("recaptcha-error");let s;try{let r=qs(this._app,n);t&&(r.body.limited_use=!0),s=await We(r,this._heartbeatServiceProvider)}catch(r){throw r.code?.includes("fetch-status-error")?(this._throttleData=_r(Number(r.customData?.httpStatus),this._throttleData),w.create("initial-throttle",{time:jt(this._throttleData.allowRequestsAfter-Date.now()),httpStatus:this._throttleData.httpStatus})):r}return this._throttleData=null,s}initialize(t){this._app=t,this._heartbeatServiceProvider=X(t,"heartbeat"),pr(t,this._siteKey).catch(()=>{})}isEqual(t){return t instanceof e?this._siteKey===t._siteKey:!1}};function _r(e,t){if(e===404||e===403)return{backoffCount:1,allowRequestsAfter:Date.now()+zs,httpStatus:e};{let n=t?t.backoffCount:0,s=bt(n,1e3,2);return{backoffCount:n+1,allowRequestsAfter:Date.now()+s,httpStatus:e}}}function yr(e){if(e&&Date.now()-e.allowRequestsAfter<=0)throw w.create("throttled",{time:jt(e.allowRequestsAfter-Date.now()),httpStatus:e.httpStatus})}function en(e=ce(),t){e=se(e);let n=X(e,"app-check");if(fe().initialized||rr(e),ze()&&Ke().then(r=>{console.log(`Firebase App Check debug token: ${r}`)}),n.isInitialized()){let r=n.getImmediate(),i=n.getOptions();if(i&&!!i.isTokenAutoRefreshEnabled==!!t.isTokenAutoRefreshEnabled&&i.provider?.isEqual(t.provider))return r;throw w.create("already-initialized",{appName:e.name})}let s=n.initialize({options:t});return wr(e,t.provider,t.isTokenAutoRefreshEnabled),E(e).isTokenAutoRefreshEnabled&&Xt(s,"INTERNAL",()=>{}),s}function wr(e,t,n=!1){let s=Vs(e,{...Gt});s.activated=!0,s.provider=t,s.cachedTokenPromise=nr(e).then(r=>(r&&z(r)&&(s.token=r,Zt(e,{token:r.token})),r)),s.isTokenAutoRefreshEnabled=n&&e.automaticDataCollectionEnabled,!e.automaticDataCollectionEnabled&&n&&$.warn("`isTokenAutoRefreshEnabled` is true but `automaticDataCollectionEnabled` was set to false during `initializeApp()`. This blocks automatic token refresh."),s.provider.initialize(e)}var Sr="app-check",Ht="app-check-internal";function Ar(){F(new A(Sr,e=>{let t=e.getProvider("app").getImmediate(),n=e.getProvider("heartbeat");return lr(t,n)},"PUBLIC").setInstantiationMode("EXPLICIT").setInstanceCreatedCallback((e,t,n)=>{e.getProvider(Ht).initialize()})),F(new A(Ht,e=>{let t=e.getProvider("app-check").getImmediate();return ur(t)},"PUBLIC").setInstantiationMode("EXPLICIT")),U(dr,fr)}Ar();var tn="@firebase/ai",Qe="3.1.0";var K="AI",Tr="global",Cr="firebasevertexai.googleapis.com",pe="v1beta",nn=Qe,Ir="gl-js",Or="hybrid",Rr=180*1e3,Dr="gemini-3.5-flash-lite";var d=class e extends k{constructor(t,n,s){let r=K,i=`${r}/${t}`,o=`${r}: ${n} (${i})`;super(t,o),this.code=t,this.customErrorData=s,Error.captureStackTrace&&Error.captureStackTrace(this,e),Object.setPrototypeOf(this,e.prototype),this.toString=()=>o}};var sn=["user","model","function","system"];var un={HARM_SEVERITY_NEGLIGIBLE:"HARM_SEVERITY_NEGLIGIBLE",HARM_SEVERITY_LOW:"HARM_SEVERITY_LOW",HARM_SEVERITY_MEDIUM:"HARM_SEVERITY_MEDIUM",HARM_SEVERITY_HIGH:"HARM_SEVERITY_HIGH",HARM_SEVERITY_UNSUPPORTED:"HARM_SEVERITY_UNSUPPORTED"};var y={STOP:"STOP",MAX_TOKENS:"MAX_TOKENS",SAFETY:"SAFETY",RECITATION:"RECITATION",OTHER:"OTHER",BLOCKLIST:"BLOCKLIST",PROHIBITED_CONTENT:"PROHIBITED_CONTENT",SPII:"SPII",MALFORMED_FUNCTION_CALL:"MALFORMED_FUNCTION_CALL",IMAGE_SAFETY:"IMAGE_SAFETY",IMAGE_PROHIBITED_CONTENT:"IMAGE_PROHIBITED_CONTENT",IMAGE_OTHER:"IMAGE_OTHER",NO_IMAGE:"NO_IMAGE",IMAGE_RECITATION:"IMAGE_RECITATION",LANGUAGE:"LANGUAGE",UNEXPECTED_TOOL_CALL:"UNEXPECTED_TOOL_CALL",TOO_MANY_TOOL_CALLS:"TOO_MANY_TOOL_CALLS",MISSING_THOUGHT_SIGNATURE:"MISSING_THOUGHT_SIGNATURE",MALFORMED_RESPONSE:"MALFORMED_RESPONSE"};var S={PREFER_ON_DEVICE:"prefer_on_device",ONLY_ON_DEVICE:"only_on_device",ONLY_IN_CLOUD:"only_in_cloud",PREFER_IN_CLOUD:"prefer_in_cloud"},R={ON_DEVICE:"on_device",IN_CLOUD:"in_cloud"};var u={ERROR:"error",REQUEST_ERROR:"request-error",RESPONSE_ERROR:"response-error",FETCH_ERROR:"fetch-error",SESSION_CLOSED:"session-closed",INVALID_CONTENT:"invalid-content",API_NOT_ENABLED:"api-not-enabled",ALREADY_INITIALIZED:"already-initialized",INVALID_SCHEMA:"invalid-schema",NO_API_KEY:"no-api-key",NO_APP_ID:"no-app-id",NO_MODEL:"no-model",NO_PROJECT_ID:"no-project-id",PARSE_FAILED:"parse-failed",UNSUPPORTED:"unsupported"};var P={AGENT_PLATFORM:"AGENT_PLATFORM",GOOGLE_AI:"GOOGLE_AI"};var ge=class{constructor(t){this.backendType=t}},j=class extends ge{constructor(){super(P.GOOGLE_AI)}_getModelPath(t,n){return`/${pe}/projects/${t}/${n}`}_getTemplatePath(t,n){return`/${pe}/projects/${t}/templates/${n}`}},me=class extends ge{constructor(t){super(P.AGENT_PLATFORM),this.location=Tr,t&&(this.location=t)}_getModelPath(t,n){return`/${pe}/projects/${t}/locations/${this.location}/${n}`}_getTemplatePath(t,n){return`/${pe}/projects/${t}/locations/${this.location}/templates/${n}`}};function vr(e){if(e instanceof j)return`${K}/googleai`;if(e instanceof me)return`${K}/agentplatform/${e.location}`;throw new d(u.ERROR,`Invalid backend: ${JSON.stringify(e.backendType)}`)}function kr(e){let t=e.split("/");if(t[0]!==K)throw new d(u.ERROR,`Invalid instance identifier, unknown prefix '${t[0]}'`);switch(t[1]){case"agentplatform":let s=t[2];if(!s)throw new d(u.ERROR,`Invalid instance identifier, unknown location '${e}'`);return new me(s);case"googleai":return new j;default:throw new d(u.ERROR,`Invalid instance identifier string: '${e}'`)}}var b=new x("@firebase/ai"),L;(function(e){e.UNAVAILABLE="unavailable",e.DOWNLOADABLE="downloadable",e.DOWNLOADING="downloading",e.AVAILABLE="available"})(L||(L={}));var dn={type:"text",languages:["en"]},Ye=[dn,{type:"image"}],qe=[dn],Ee=class e{constructor(t,n,s){this.languageModelProvider=t,this.mode=n,this.downloadPromise=null,this.onDeviceParams={createOptions:{expectedInputs:Ye,expectedOutputs:qe}},s&&(this.onDeviceParams=s,this.onDeviceParams.createOptions?(this.onDeviceParams.createOptions.expectedInputs||(this.onDeviceParams.createOptions.expectedInputs=Ye),this.onDeviceParams.createOptions.expectedOutputs||(this.onDeviceParams.createOptions.expectedOutputs=qe)):this.onDeviceParams.createOptions={expectedInputs:Ye,expectedOutputs:qe})}async isAvailable(t){if(!this.mode)return b.debug("On-device inference unavailable because mode is undefined."),!1;if(this.mode===S.ONLY_IN_CLOUD)return b.debug('On-device inference unavailable because mode is "only_in_cloud".'),!1;let n=await this.languageModelProvider?.availability(this.onDeviceParams.createOptions);if(this.mode===S.ONLY_ON_DEVICE){if(n===L.UNAVAILABLE)throw new d(u.API_NOT_ENABLED,"Local LanguageModel API not available in this environment.");if(n===L.DOWNLOADABLE||n===L.DOWNLOADING){b.debug("Waiting for download of LanguageModel to complete.");try{await this.downloadPromise}catch(s){throw new d(u.ERROR,s.message)}return!0}return!0}return n!==L.AVAILABLE?(b.debug(`On-device inference unavailable because availability is "${n}".`),!1):e.isOnDeviceRequest(t)?!0:(b.debug("On-device inference unavailable because request is incompatible."),!1)}async generateContent(t){let n=await this.createSession(),s=await Promise.all(t.contents.map(e.toLanguageModelMessage)),r=await n.prompt(s,this.onDeviceParams.promptOptions);return e.toResponse(r)}async generateContentStream(t){let n=await this.createSession(),s=await Promise.all(t.contents.map(e.toLanguageModelMessage)),r=n.promptStreaming(s,this.onDeviceParams.promptOptions);return e.toStreamResponse(r)}async countTokens(t){throw new d(u.REQUEST_ERROR,"Count Tokens is not yet available for on-device model.")}static isOnDeviceRequest(t){if(t.contents.length===0)return b.debug("Empty prompt rejected for on-device inference."),!1;for(let n of t.contents){if(n.parts.some(s=>"functionResponse"in s))return b.debug("Content with a function response part rejected for on-device inference."),!1;for(let s of n.parts)if("inlineData"in s&&s.inlineData&&e.SUPPORTED_MIME_TYPES.indexOf(s.inlineData.mimeType)===-1)return b.debug(`Unsupported mime type "${s.inlineData.mimeType}" rejected for on-device inference.`),!1}return!0}async downloadIfAvailable(t){let n=await this.languageModelProvider?.availability(this.onDeviceParams.createOptions);return(n===L.DOWNLOADABLE||n===L.DOWNLOADING)&&this.download(t),n}download(t){if(this.downloadPromise)return;let n={...this.onDeviceParams.createOptions};n&&!n.monitor&&t&&(n.monitor=s=>{s.addEventListener("downloadprogress",r=>{t(r.loaded)})}),this.downloadPromise=this.languageModelProvider?.create(n).finally(()=>{this.downloadPromise=null})}static async toLanguageModelMessage(t){let n=await Promise.all(t.parts.map(e.toLanguageModelMessageContent));return{role:e.toLanguageModelMessageRole(t.role),content:n}}static async toLanguageModelMessageContent(t){if("text"in t&&typeof t.text=="string")return{type:"text",value:t.text};if("inlineData"in t&&t.inlineData){let s=await(await fetch(`data:${t.inlineData.mimeType};base64,${t.inlineData.data}`)).blob();return{type:"image",value:await createImageBitmap(s)}}throw new d(u.REQUEST_ERROR,"Processing of this Part type is not currently supported.")}static toLanguageModelMessageRole(t){return t==="model"?"assistant":"user"}async createSession(){if(!this.languageModelProvider)throw new d(u.UNSUPPORTED,"Chrome AI requested for unsupported browser version.");let t=await this.languageModelProvider.create(this.onDeviceParams.createOptions);return this.oldSession&&this.oldSession.destroy(),this.oldSession=t,t}static toResponse(t){return{json:async()=>({candidates:[{content:{parts:[{text:t}]}}]})}}static toStreamResponse(t){let n=new TextEncoder;return{body:t.pipeThrough(new TransformStream({transform(s,r){let i=JSON.stringify({candidates:[{content:{role:"model",parts:[{text:s}]}}]});r.enqueue(n.encode(`data: ${i}

`))}}))}}};Ee.SUPPORTED_MIME_TYPES=["image/jpeg","image/png"];function Nr(e,t,n){let r=(t||Y()).LanguageModel;if(r&&e)return new Ee(r,e,n)}var Ze=class{constructor(t,n,s,r,i){this.app=t,this.backend=n,this.chromeAdapterFactory=i;let o=r?.getImmediate({optional:!0}),a=s?.getImmediate({optional:!0});this.auth=a||null,this.appCheck=o||null}_delete(){return Promise.resolve()}set options(t){this._options=t}get options(){return this._options}};function Lr(e,{instanceIdentifier:t}){if(!t)throw new d(u.ERROR,"AIService instance identifier is undefined.");let n=kr(t),s=e.getProvider("app").getImmediate(),r=e.getProvider("auth-internal"),i=e.getProvider("app-check-internal");return new Ze(s,n,r,i,Nr)}function Pr(e){if(e.app?.options?.apiKey)if(e.app?.options?.projectId){if(!e.app?.options?.appId)throw new d(u.NO_APP_ID,'The "appId" field is empty in the local Firebase config. Firebase AI requires this field to contain a valid app ID.')}else throw new d(u.NO_PROJECT_ID,'The "projectId" field is empty in the local Firebase config. Firebase AI requires this field to contain a valid project ID.');else throw new d(u.NO_API_KEY,'The "apiKey" field is empty in the local Firebase config. Firebase AI requires this field to contain a valid API key.');let t={apiKey:e.app.options.apiKey,project:e.app.options.projectId,appId:e.app.options.appId,automaticDataCollectionEnabled:e.app.automaticDataCollectionEnabled,backend:e.backend};if(kt(e.app)&&e.app.settings.appCheckToken){let n=e.app.settings.appCheckToken;t.getAppCheckToken=()=>Promise.resolve({token:n})}else e.appCheck&&(e.options?.useLimitedUseAppCheckTokens?t.getAppCheckToken=()=>e.appCheck.getLimitedUseToken():t.getAppCheckToken=()=>e.appCheck.getToken());return e.auth&&(t.getAuthToken=()=>e.auth.getToken()),t}var et=class e{constructor(t,n){this._apiSettings=Pr(t),this.model=e.normalizeModelName(n,this._apiSettings.backend.backendType)}static normalizeModelName(t,n){return n===P.GOOGLE_AI?e.normalizeGoogleAIModelName(t):e.normalizeVertexAIModelName(t)}static normalizeGoogleAIModelName(t){return`models/${t}`}static normalizeVertexAIModelName(t){let n;return t.includes("/")?t.startsWith("models/")?n=`publishers/google/${t}`:n=t:n=`publishers/google/models/${t}`,n}};var Mr="Timeout has expired.",Je="AbortError",tt=class{constructor(t){this.params=t}toString(){let t=new URL(this.baseUrl);return t.pathname=this.pathname,t.search=this.queryParams.toString(),t.toString()}get pathname(){return this.params.templateId?`${this.params.apiSettings.backend._getTemplatePath(this.params.apiSettings.project,this.params.templateId)}:${this.params.task}`:`${this.params.apiSettings.backend._getModelPath(this.params.apiSettings.project,this.params.model)}:${this.params.task}`}get baseUrl(){return this.params.singleRequestOptions?.baseUrl??`https://${Cr}`}get queryParams(){let t=new URLSearchParams;return this.params.stream&&t.set("alt","sse"),t}};function xr(e){let t=[];return t.push(`${Ir}/${nn}`),t.push(`fire/${nn}`),(e.params.apiSettings.inferenceMode===S.PREFER_ON_DEVICE||e.params.apiSettings.inferenceMode===S.PREFER_IN_CLOUD)&&t.push(Or),t.join(" ")}async function Ur(e){let t=new Headers;if(t.append("Content-Type","application/json"),t.append("x-goog-api-client",xr(e)),t.append("x-goog-api-key",e.params.apiSettings.apiKey),e.params.apiSettings.automaticDataCollectionEnabled&&t.append("X-Firebase-Appid",e.params.apiSettings.appId),e.params.apiSettings.getAppCheckToken){let n=await e.params.apiSettings.getAppCheckToken();n&&(t.append("X-Firebase-AppCheck",n.token),n.error&&b.warn(`Unable to obtain a valid App Check token: ${n.error.message}`))}if(e.params.apiSettings.getAuthToken){let n=await e.params.apiSettings.getAuthToken();n&&t.append("Authorization",`Firebase ${n.accessToken}`)}return t}async function it(e,t){let n=new tt(e),s,r=e.singleRequestOptions?.signal,i=e.singleRequestOptions?.timeout!=null&&e.singleRequestOptions.timeout>=0?e.singleRequestOptions.timeout:Rr,o=new AbortController,a=setTimeout(()=>{o.abort(new DOMException(Mr,Je)),b.debug(`Aborting request to ${n} due to timeout (${i}ms)`)},i),c=AbortSignal.any(r?[r,o.signal]:[o.signal]);if(r&&r.aborted)throw clearTimeout(a),new DOMException(r.reason??"Aborted externally before fetch",Je);try{let l={method:"POST",headers:await Ur(n),signal:c,body:t};if(s=await fetch(n.toString(),l),!s.ok){let h="",p;try{let m=await s.json();h=m.error.message,m.error.details&&(h+=` ${JSON.stringify(m.error.details)}`,p=m.error.details)}catch{}throw s.status===403&&p&&p.some(m=>m.reason==="SERVICE_DISABLED")&&p.some(m=>m.links?.[0]?.description.includes("Google developers console API activation"))?new d(u.API_NOT_ENABLED,`The Firebase AI SDK requires the Firebase AI API ('firebasevertexai.googleapis.com') to be enabled in your Firebase project. Enable this API by visiting the Firebase Console at https://console.firebase.google.com/project/${n.params.apiSettings.project}/ailogic/ and clicking "Get started". If you enabled this API recently, wait a few minutes for the action to propagate to our systems and then retry.`,{status:s.status,statusText:s.statusText,errorDetails:p}):new d(u.FETCH_ERROR,`Error fetching from ${n}: [${s.status} ${s.statusText}] ${h}`,{status:s.status,statusText:s.statusText,errorDetails:p})}}catch(l){let h=l;throw l.code!==u.FETCH_ERROR&&l.code!==u.API_NOT_ENABLED&&l instanceof Error&&l.name!==Je&&(h=new d(u.ERROR,`Error fetching from ${n.toString()}: ${l.message}`),h.stack=l.stack),h}finally{clearTimeout(a)}return s}function he(e){if(e.candidates&&e.candidates.length>0){if(e.candidates.length>1&&b.warn(`This response had ${e.candidates.length} candidates. Returning text from the first candidate only. Access response.candidates directly to use the other candidates.`),hn(e.candidates[0]))throw new d(u.RESPONSE_ERROR,`Response error: ${V(e)}. Response body stored in error.response`,{response:e});return!0}else return!1}function D(e){return"type"in e&&e.type?e:e.text!==void 0?{...e,type:"text"}:e.inlineData!==void 0?{...e,type:"inlineData"}:e.functionCall!==void 0?{...e,type:"functionCall"}:e.functionResponse!==void 0?{...e,type:"functionResponse"}:e.fileData!==void 0?{...e,type:"fileData"}:e.executableCode!==void 0?{...e,type:"executableCode"}:e.codeExecutionResult!==void 0?{...e,type:"codeExecutionResult"}:e}function be(e,t=R.IN_CLOUD){if(e.candidates?.[0]&&!e.candidates[0].hasOwnProperty("index")&&(e.candidates[0].index=0),e.candidates)for(let s of e.candidates)s.content?.parts&&(s.content.parts=s.content.parts.map(D));let n=Fr(e);return n.inferenceSource=t,n}function Fr(e){return e.text=()=>{if(he(e))return rn(e,t=>!("thought"in t&&t.thought));if(e.promptFeedback)throw new d(u.RESPONSE_ERROR,`Text not available. ${V(e)}`,{response:e});return""},e.thoughtSummary=()=>{if(he(e)){let t=rn(e,n=>!!("thought"in n&&n.thought));return t===""?void 0:t}else if(e.promptFeedback)throw new d(u.RESPONSE_ERROR,`Thought summary not available. ${V(e)}`,{response:e})},e.inlineDataParts=()=>{if(he(e))return $r(e);if(e.promptFeedback)throw new d(u.RESPONSE_ERROR,`Data not available. ${V(e)}`,{response:e})},e.functionCalls=()=>{if(he(e))return fn(e);if(e.promptFeedback)throw new d(u.RESPONSE_ERROR,`Function call not available. ${V(e)}`,{response:e})},e}function rn(e,t){let n=[];if(e.candidates?.[0].content?.parts)for(let s of e.candidates?.[0].content?.parts){let r=D(s);r.type==="text"&&t(r)&&n.push(r.text)}return n.length>0?n.join(""):""}function fn(e){if(!e)return;let t=[];if(e.candidates?.[0].content?.parts)for(let n of e.candidates?.[0].content?.parts){let s=D(n);s.type==="functionCall"&&t.push(s.functionCall)}if(t.length>0)return t}function $r(e){let t=[];if(e.candidates?.[0].content?.parts)for(let n of e.candidates?.[0].content?.parts){let s=D(n);s.type==="inlineData"&&t.push(s)}if(t.length>0)return t}var Br=[y.RECITATION,y.SAFETY,y.BLOCKLIST,y.PROHIBITED_CONTENT,y.SPII,y.MALFORMED_FUNCTION_CALL,y.IMAGE_SAFETY,y.IMAGE_PROHIBITED_CONTENT,y.IMAGE_OTHER,y.NO_IMAGE,y.IMAGE_RECITATION,y.LANGUAGE,y.UNEXPECTED_TOOL_CALL,y.TOO_MANY_TOOL_CALLS,y.MISSING_THOUGHT_SIGNATURE,y.MALFORMED_RESPONSE];function hn(e){return!!e.finishReason&&Br.some(t=>t===e.finishReason)}function V(e){let t="";if((!e.candidates||e.candidates.length===0)&&e.promptFeedback)t+="Response was blocked",e.promptFeedback?.blockReason&&(t+=` due to ${e.promptFeedback.blockReason}`),e.promptFeedback?.blockReasonMessage&&(t+=`: ${e.promptFeedback.blockReasonMessage}`);else if(e.candidates?.[0]){let n=e.candidates[0];hn(n)&&(t+=`Candidate was blocked due to ${n.finishReason}`,n.finishMessage&&(t+=`: ${n.finishMessage}`))}return t}function ot(e){if(e!=null){if(typeof e=="string")return{role:"system",parts:[{type:"text",text:e}]};if(e.type==="text"||"text"in e&&typeof e.text=="string")return{role:"system",parts:[M(D(e))]};if(e.parts){let t=e.parts.map(n=>M(D(n)));return e.role?{...e,parts:t}:{role:"system",parts:t}}}}function Z(e){let t=[];if(typeof e=="string")t=[{type:"text",text:e}];else for(let n of e)typeof n=="string"?t.push({type:"text",text:n}):t.push(M(D(n)));return Hr(t)}function Hr(e){let t={role:"user",parts:[]},n=!1,s=!1;for(let r of e)r.type==="functionResponse"||"functionResponse"in r?s=!0:n=!0,t.parts.push(r);if(n&&s)throw new d(u.INVALID_CONTENT,"Within a single message, FunctionResponse cannot be mixed with other type of Part in the request for sending chat message.");if(!n&&!s)throw new d(u.INVALID_CONTENT,"No Content is provided for sending chat message.");return t}function Xe(e){let t;if(e.contents){let n=e;t={...n,contents:n.contents.map(s=>({...s,parts:s.parts?s.parts.map(D):[]}))}}else t={contents:[Z(e)]};return e.systemInstruction&&(t.systemInstruction=ot(e.systemInstruction)),t}function Gr(e){return e.parts&&Array.isArray(e.parts)?{...e,parts:e.parts.map(at)}:e}function at(e){let t;if("type"in e){let{type:n,...s}=e;t=s}else t=e;return t.functionResponse&&(t={...t,functionResponse:Gr(t.functionResponse)}),t}function ct(e){return e.parts?{...e,parts:e.parts.map(at)}:e}function pn(e){return e==null||typeof e=="string"?e:"parts"in e&&Array.isArray(e.parts)?ct(e):at(e)}function gn(e){let t={...e};return t.contents&&(t.contents=t.contents.map(ct)),t.systemInstruction&&(t.systemInstruction=pn(t.systemInstruction)),t}function Vr(e){let t={...e};return t.contents&&(t.contents=t.contents.map(ct)),t.systemInstruction&&(t.systemInstruction=pn(t.systemInstruction)),t}function mn(e){if(e.safetySettings?.forEach(t=>{if(t.method)throw new d(u.UNSUPPORTED,"SafetySetting.method is not supported in the the Gemini Developer API. Please remove this property.")}),e.generationConfig?.topK){let t=Math.round(e.generationConfig.topK);t!==e.generationConfig.topK&&(b.warn("topK in GenerationConfig has been rounded to the nearest integer to match the format for requests to the Gemini Developer API."),e.generationConfig.topK=t)}return e}function lt(e){return{candidates:e.candidates?Wr(e.candidates):void 0,promptFeedback:e.promptFeedback?zr(e.promptFeedback):void 0,usageMetadata:e.usageMetadata}}function jr(e,t){return{generateContentRequest:{model:t,...e}}}function Wr(e){let t=[],n;return t&&e.forEach(s=>{let r;if(s.citationMetadata&&(r={citations:s.citationMetadata.citationSources}),s.safetyRatings&&(n=s.safetyRatings.map(o=>({...o,severity:o.severity??un.HARM_SEVERITY_UNSUPPORTED,probabilityScore:o.probabilityScore??0,severityScore:o.severityScore??0}))),s.content?.parts?.some(o=>"videoMetadata"in o&&o.videoMetadata))throw new d(u.UNSUPPORTED,"Part.videoMetadata is not supported in the Gemini Developer API. Please remove this property.");let i={index:s.index,content:s.content,finishReason:s.finishReason,finishMessage:s.finishMessage,safetyRatings:n,citationMetadata:r,groundingMetadata:s.groundingMetadata,urlContextMetadata:s.urlContextMetadata};t.push(i)}),t}function zr(e){let t=[];return(e.safetyRatings??[]).forEach(s=>{t.push({category:s.category,probability:s.probability,severity:s.severity??un.HARM_SEVERITY_UNSUPPORTED,probabilityScore:s.probabilityScore??0,severityScore:s.severityScore??0,blocked:s.blocked})}),{blockReason:e.blockReason,safetyRatings:t,blockReasonMessage:e.blockReasonMessage}}var on=/^data\: (.*)(?:\n\n|\r\r|\r\n\r\n)/;async function Kr(e,t,n){let s=e.body.pipeThrough(new TextDecoderStream("utf8",{fatal:!0})),r=Xr(s),[i,o]=r.tee(),{response:a,firstValue:c}=await Yr(o,t,n);return{stream:Jr(i,t,n),response:a,firstValue:c}}async function Yr(e,t,n){let[s,r]=e.tee(),i=s.getReader(),{value:o}=await i.read();return{firstValue:o,response:qr(r,t,n)}}async function qr(e,t,n){let s=[],r=e.getReader();for(;;){let{done:i,value:o}=await r.read();if(i){let a=Qr(s);return t.backend.backendType===P.GOOGLE_AI&&(a=lt(a)),be(a,n)}s.push(o)}}async function*Jr(e,t,n){let s=e.getReader();for(;;){let{value:r,done:i}=await s.read();if(i)break;let o;t.backend.backendType===P.GOOGLE_AI?o=be(lt(r),n):o=be(r,n);let a=o.candidates?.[0];!a?.content?.parts&&!a?.finishReason&&!a?.citationMetadata&&!a?.urlContextMetadata||(yield o)}}function Xr(e){let t=e.getReader();return new ReadableStream({start(s){let r="";return i();function i(){return t.read().then(({value:o,done:a})=>{if(a){if(r.trim()){s.error(new d(u.PARSE_FAILED,"Failed to parse stream"));return}s.close();return}r+=o;let c=r.match(on),l;for(;c;){try{l=JSON.parse(c[1])}catch{s.error(new d(u.PARSE_FAILED,`Error parsing JSON response: "${c[1]}`));return}s.enqueue(l),r=r.substring(c[0].length),c=r.match(on)}return i()})}}})}function Qr(e){let n={promptFeedback:e[e.length-1]?.promptFeedback};for(let s of e)if(s.candidates)for(let r of s.candidates){let i=r.index||0;n.candidates||(n.candidates=[]),n.candidates[i]||(n.candidates[i]={index:r.index}),n.candidates[i].citationMetadata=r.citationMetadata,n.candidates[i].finishReason=r.finishReason,n.candidates[i].finishMessage=r.finishMessage,n.candidates[i].safetyRatings=r.safetyRatings,n.candidates[i].groundingMetadata=r.groundingMetadata;let o=r.urlContextMetadata;if(typeof o=="object"&&o!==null&&Object.keys(o).length>0&&(n.candidates[i].urlContextMetadata=o),r.content){if(!r.content.parts)continue;n.candidates[i].content||(n.candidates[i].content={role:r.content.role||"user",parts:[]});for(let a of r.content.parts){if("text"in a&&a.text==="")continue;if(Object.keys(a).length===0)throw new d(u.INVALID_CONTENT,"Part should have at least one property, but there are none. This is likely caused by a malformed response from the backend.");let c=D({...a});Object.keys(c).length>0&&n.candidates[i].content.parts.push(c)}}}return n}var Zr=[u.FETCH_ERROR,u.ERROR,u.API_NOT_ENABLED];async function En(e,t,n,s){if(!t)return{response:await s(),inferenceSource:R.IN_CLOUD};switch(t.mode){case S.ONLY_ON_DEVICE:if(await t.isAvailable(e))return{response:await n(),inferenceSource:R.ON_DEVICE};throw new d(u.UNSUPPORTED,"Inference mode is ONLY_ON_DEVICE, but an on-device model is not available.");case S.ONLY_IN_CLOUD:return{response:await s(),inferenceSource:R.IN_CLOUD};case S.PREFER_IN_CLOUD:try{return{response:await s(),inferenceSource:R.IN_CLOUD}}catch(r){if(r instanceof d&&Zr.includes(r.code)&&await t.isAvailable(e))return{response:await n(),inferenceSource:R.ON_DEVICE};throw r}case S.PREFER_ON_DEVICE:return await t.isAvailable(e)?{response:await n(),inferenceSource:R.ON_DEVICE}:{response:await s(),inferenceSource:R.IN_CLOUD};default:throw new d(u.ERROR,`Unexpected infererence mode: ${t.mode}`)}}async function ei(e,t,n,s){return n=gn(n),e.backend.backendType===P.GOOGLE_AI&&(n=mn(n)),it({task:"streamGenerateContent",model:t,apiSettings:e,stream:!0,singleRequestOptions:s},JSON.stringify(n))}async function bn(e,t,n,s,r){let i=await En(n,s,()=>s.generateContentStream(n),()=>ei(e,t,n,r));return Kr(i.response,e,i.inferenceSource)}async function ti(e,t,n,s){return n=gn(n),e.backend.backendType===P.GOOGLE_AI&&(n=mn(n)),it({model:t,task:"generateContent",apiSettings:e,stream:!1,singleRequestOptions:s},JSON.stringify(n))}async function _n(e,t,n,s,r){let i=await En(n,s,()=>s.generateContent(n),()=>ti(e,t,n,r)),o=await ni(i.response,e);return{response:be(o,i.inferenceSource)}}async function ni(e,t){let n=await e.json();return t.backend.backendType===P.GOOGLE_AI?lt(n):n}var an="SILENT_ERROR",cn=10,nt=class{constructor(t,n,s){this.params=n,this.requestOptions=s,this._history=[],this._sendPromise=Promise.resolve(),this._apiSettings=t}async getHistory(){return await this._sendPromise,M(this._history).map(t=>({...t,parts:t.parts?t.parts.map(D):[]}))}async _sendMessage(t,n){let s={};await this._sendPromise;let r=[];return this._sendPromise=this._sendPromise.then(async()=>{let i,o=0,a=this.requestOptions?.maxSequentialFunctionCalls??cn;do{let c;if(i){o++;let p=await this._callFunctionsAsNeeded(i);c=Z(p)}else c=Z(t);let l=this._formatRequest(c,[...r]);r.push(c);let h=await this._callGenerateContent(l,n);if(h)if(s=h,i=this._getCallableFunctionCalls(h.response),h.response.candidates&&h.response.candidates.length>0){let p={parts:h.response.candidates?.[0].content.parts||[],role:h.response.candidates?.[0].content.role||"model"};r.push(M(p))}else{let p=V(h.response);p&&b.warn(`sendMessage() was unsuccessful. ${p}. Inspect response object for details.`)}else i=void 0}while(i&&o<a);i&&o>=a&&b.warn(`Automatic function calling exceeded the limit of ${a} function calls. Returning last model response.`)}),await this._sendPromise,this._history=this._history.concat(r),s}async _sendMessageStream(t,n){await this._sendPromise;let s=[],i=(async()=>{let o,a=0,c=this.requestOptions?.maxSequentialFunctionCalls??cn,l;do{let h;if(o){a++;let m=await this._callFunctionsAsNeeded(o);h=Z(m)}else h=Z(t);let p=this._formatRequest(h,[...s]);if(s.push(h),l=await this._callGenerateContentStream(p,n),o=this._getCallableFunctionCalls(l.firstValue),o&&l.firstValue&&l.firstValue.candidates&&l.firstValue.candidates.length>0){let m={...l.firstValue.candidates[0].content};m.role||(m.role="model"),s.push(m)}}while(o&&a<c);return o&&a>=c&&b.warn(`Automatic function calling exceeded the limit of ${c} function calls. Returning last model response.`),{stream:l.stream,response:l.response}})();return this._sendPromise=this._sendPromise.then(async()=>i).catch(o=>{throw new Error(an)}).then(o=>o.response).then(o=>{if(o.candidates&&o.candidates.length>0){this._history=this._history.concat(s);let a={...o.candidates[0].content};a.role||(a.role="model"),this._history.push(M(a))}else{let a=V(o);a&&b.warn(`sendMessageStream() was unsuccessful. ${a}. Inspect response object for details.`)}}).catch(o=>{o.message!==an&&o.name!=="AbortError"&&b.error(o)}),i}_getCallableFunctionCalls(t){let n=this.params?.tools?.find(r=>r.functionDeclarations);if(!n?.functionDeclarations)return;let s=fn(t);if(s){for(let r of s)if(!n.functionDeclarations?.some(o=>o.name===r.name&&typeof o.functionReference=="function"))return;return s}}async _callFunctionsAsNeeded(t){let n=[],s=[],r=this.params?.tools?.find(i=>i.functionDeclarations);if(r&&r.functionDeclarations){for(let o of t){let a=r.functionDeclarations.find(c=>c.name===o.name);if(a?.functionReference){let c=Promise.resolve(a.functionReference(o.args)).catch(l=>{let h=new d(u.ERROR,`Error in user-defined function "${a.name}": ${l.message}`);throw h.stack=l.stack,h});n.push({name:o.name,id:o.id,results:c}),s.push(c)}}await Promise.all(s);let i=[];for(let{name:o,id:a,results:c}of n){let l={name:o,response:await c};a&&(l.id=a),i.push({type:"functionResponse",functionResponse:l})}return i}else throw new d(u.REQUEST_ERROR,'No function declarations were provided in "tools".')}};var si=["text","inlineData","functionCall","functionResponse","thought","thoughtSignature"],ri={user:["text","inlineData","functionResponse"],function:["functionResponse"],model:["text","functionCall","thought","thoughtSignature"],system:["text"]},ln={user:["model"],function:["model"],model:["user","function"],system:[]};function ii(e){let t=null;for(let n of e){let{role:s,parts:r}=n;if(!t&&s!=="user")throw new d(u.INVALID_CONTENT,`First Content should be with role 'user', got ${s}`);if(!sn.includes(s))throw new d(u.INVALID_CONTENT,`Each item should include role field. Got ${s} but valid roles are: ${JSON.stringify(sn)}`);if(!Array.isArray(r))throw new d(u.INVALID_CONTENT,"Content should have 'parts' property with an array of Parts");if(r.length===0)throw new d(u.INVALID_CONTENT,"Each Content should have at least one part");let i={text:0,inlineData:0,functionCall:0,functionResponse:0,thought:0,thoughtSignature:0,fileData:0,executableCode:0,codeExecutionResult:0};for(let a of r){if(a.type)i[a.type]+=1;else for(let c of["text","inlineData","functionCall","functionResponse","fileData","executableCode","codeExecutionResult"])c in a&&(i[c]+=1);"thought"in a&&a.thought&&(i.thought+=1),"thoughtSignature"in a&&a.thoughtSignature&&(i.thoughtSignature+=1)}let o=ri[s];for(let a of si)if(!o.includes(a)&&i[a]>0)throw new d(u.INVALID_CONTENT,`Content with role '${s}' can't contain '${a}' part`);if(t&&!ln[s].includes(t.role))throw new d(u.INVALID_CONTENT,`Content with role '${s}' can't follow '${t.role}'. Valid previous roles: ${JSON.stringify(ln)}`);t=n}}var st=class extends nt{constructor(t,n,s,r,i){super(t,r,i),this.model=n,this.chromeAdapter=s,this.params=r,this.requestOptions=i,r?.history&&(ii(r.history),this._history=M(r.history)),this.params?.systemInstruction!=null&&(this.params={...this.params,systemInstruction:ot(this.params.systemInstruction)})}_formatRequest(t,n){return{safetySettings:this.params?.safetySettings,generationConfig:this.params?.generationConfig,tools:this.params?.tools,toolConfig:this.params?.toolConfig,systemInstruction:this.params?.systemInstruction,contents:[...this._history,...n,t]}}_callGenerateContent(t,n){return _n(this._apiSettings,this.model,t,this.chromeAdapter,{...this.requestOptions,...n})}_callGenerateContentStream(t,n){return bn(this._apiSettings,this.model,t,this.chromeAdapter,{...this.requestOptions,...n})}async sendMessage(t,n){return this._sendMessage(t,n)}async sendMessageStream(t,n){return this._sendMessageStream(t,n)}};async function oi(e,t,n,s){n=Vr(n);let r="";if(e.backend.backendType===P.GOOGLE_AI){let o=jr(n,t);r=JSON.stringify(o)}else r=JSON.stringify(n);return(await it({model:t,task:"countTokens",apiSettings:e,stream:!1,singleRequestOptions:s},r)).json()}async function ai(e,t,n,s,r){if(s?.mode===S.ONLY_ON_DEVICE)throw new d(u.UNSUPPORTED,"countTokens() is not supported for on-device models.");return oi(e,t,n,r)}var rt=class extends et{constructor(t,n,s,r){super(t,n.model),this.chromeAdapter=r,this.generationConfig=n.generationConfig||{},ci(this.generationConfig),this.safetySettings=n.safetySettings||[],this.tools=n.tools,this.toolConfig=n.toolConfig,this.systemInstruction=ot(n.systemInstruction),this.requestOptions=s||{}}async initializeDeviceModel(t){if(!this.chromeAdapter||this.chromeAdapter.mode===S.ONLY_IN_CLOUD)return;if(await this.chromeAdapter.downloadIfAvailable(t)===L.UNAVAILABLE){let s=new d(u.API_NOT_ENABLED,"Local LanguageModel API not available in this environment.");if(this.chromeAdapter.mode===S.ONLY_ON_DEVICE)throw s;b.debug(s.message)}await this.chromeAdapter.downloadPromise}async generateContent(t,n){let s=Xe(t);return _n(this._apiSettings,this.model,{generationConfig:this.generationConfig,safetySettings:this.safetySettings,tools:this.tools,toolConfig:this.toolConfig,systemInstruction:this.systemInstruction,...s},this.chromeAdapter,{...this.requestOptions,...n})}async generateContentStream(t,n){let s=Xe(t),{stream:r,response:i}=await bn(this._apiSettings,this.model,{generationConfig:this.generationConfig,safetySettings:this.safetySettings,tools:this.tools,toolConfig:this.toolConfig,systemInstruction:this.systemInstruction,...s},this.chromeAdapter,{...this.requestOptions,...n});return{stream:r,response:i}}startChat(t){return new st(this._apiSettings,this.model,this.chromeAdapter,{tools:this.tools,toolConfig:this.toolConfig,systemInstruction:this.systemInstruction,generationConfig:this.generationConfig,safetySettings:this.safetySettings,...t},this.requestOptions)}async countTokens(t,n){let s=Xe(t);return ai(this._apiSettings,this.model,s,this.chromeAdapter,{...this.requestOptions,...n})}};function ci(e){if(e.thinkingConfig?.thinkingBudget!=null&&e.thinkingConfig?.thinkingLevel)throw new d(u.UNSUPPORTED,"Cannot set both thinkingBudget and thinkingLevel in a config.");if(e.responseSchema!=null&&e.responseJsonSchema!=null)throw new d(u.UNSUPPORTED,"Cannot set both responseSchema and responseJsonSchema in a config.");if((e.responseSchema!=null||e.responseJsonSchema!=null)&&e.responseMimeType!=="application/json"&&e.responseMimeType!=="text/x.enum")throw new d(u.UNSUPPORTED,'responseMimeType must be set to "application/json" or "text/x.enum" if responseSchema or responseJsonSchema are set.')}var li="audio-processor",Vi=`
  class AudioProcessor extends AudioWorkletProcessor {
    constructor(options) {
      super();
      this.targetSampleRate = options.processorOptions.targetSampleRate;
      // 'sampleRate' is a global variable available inside the AudioWorkletGlobalScope,
      // representing the native sample rate of the AudioContext.
      this.inputSampleRate = sampleRate;
    }

    /**
     * This method is called by the browser's audio engine for each block of audio data.
     * Input is a single input, with a single channel (input[0][0]).
     */
    process(inputs) {
      const input = inputs[0];
      if (input && input.length > 0 && input[0].length > 0) {
        const pcmData = input[0]; // Float32Array of raw audio samples.
        
        // Simple linear interpolation for resampling.
        const resampled = new Float32Array(Math.round(pcmData.length * this.targetSampleRate / this.inputSampleRate));
        const ratio = pcmData.length / resampled.length;
        for (let i = 0; i < resampled.length; i++) {
          resampled[i] = pcmData[Math.floor(i * ratio)];
        }

        // Convert Float32 (-1, 1) samples to Int16 (-32768, 32767)
        const resampledInt16 = new Int16Array(resampled.length);
        for (let i = 0; i < resampled.length; i++) {
          const sample = Math.max(-1, Math.min(1, resampled[i]));
          if (sample < 0) {
            resampledInt16[i] = sample * 32768;
          } else {
            resampledInt16[i] = sample * 32767;
          }
        }
        
        this.port.postMessage(resampledInt16);
      }
      // Return true to keep the processor alive and processing the next audio block.
      return true;
    }
  }

  // Register the processor with a name that can be used to instantiate it from the main thread.
  registerProcessor('${li}', AudioProcessor);
`;function yn(e=ce(),t){e=se(e);let n=X(e,K),s=t?.backend??new j,r=vr(s),i=n.getImmediate({identifier:r}),o=i.options;if(o){let a=t?.useLimitedUseAppCheckTokens,c=!!o.useLimitedUseAppCheckTokens;if(a!=null&&!!a!==c)throw new d(u.ALREADY_INITIALIZED,`getAI() has already been called for app "${e.name}" and this backend with useLimitedUseAppCheckTokens: ${c}. This option cannot be changed after the AI instance has been initialized. Pass the desired options to the first getAI() call for this app and backend, or omit useLimitedUseAppCheckTokens to reuse the existing instance.`);return i}return i.options={useLimitedUseAppCheckTokens:t?.useLimitedUseAppCheckTokens??!1},i}var ui=["mode","onDeviceParams","inCloudParams"];function wn(e,t,n){let s=t,r;if(s.mode){for(let a of Object.keys(t))ui.includes(a)||b.warn(`When a hybrid inference mode is specified (mode is currently set to ${s.mode}), "${a}" cannot be configured at the top level. Configuration for in-cloud and on-device must be done separately in inCloudParams and onDeviceParams. Configuration values set outside of inCloudParams and onDeviceParams will be ignored.`);r=s.inCloudParams||{model:Dr}}else r=t;if(!r.model)throw new d(u.NO_MODEL,"Must provide a model name. Example: getGenerativeModel({ model: 'my-model-name' })");let i=e.chromeAdapterFactory?.(s.mode,typeof window>"u"?void 0:window,s.onDeviceParams),o=new rt(e,r,n,i);return o._apiSettings.inferenceMode=s.mode,o}function di(){F(new A(K,Lr,"PUBLIC").setMultipleInstances(!0)),U(tn,Qe),U(tn,Qe,"esm2020")}di();function Sn({sdk:e,host:t,activationTimeoutMs:n=85e3}){let s=null,r=null,i=null,o=!1,a=null,c=new Map,l={expectedInputs:[{type:"text",languages:["en","es"]}],expectedOutputs:[{type:"text",languages:["en","es"]}]};function h(f){return f&&["apiKey","projectId","webAppId","messagingSenderId","webAppCheckSiteKey"].every(_=>typeof f[_]=="string"&&f[_].trim().length>0)&&(!f.appCheckDebug||["localhost","127.0.0.1","[::1]"].includes(t.location.hostname))}function p(f){let _=JSON.stringify([f.apiKey,f.projectId,f.webAppId,f.messagingSenderId,f.webAppCheckSiteKey,!!f.appCheckDebug,f.authDomain||""]);if(s){if(_!==i)throw new Error("Reload before changing Firebase configuration");return}let T=e.initializeApp({apiKey:f.apiKey,projectId:f.projectId,appId:f.webAppId,messagingSenderId:f.messagingSenderId,...f.authDomain?{authDomain:f.authDomain}:{}},"poketmaister-local-ai"),v=()=>{f.appCheckDebug&&(t.FIREBASE_APPCHECK_DEBUG_TOKEN=!0),e.initializeAppCheck(T,{provider:new e.ReCaptchaEnterpriseProvider(f.webAppCheckSiteKey),isTokenAutoRefreshEnabled:!0})};t.navigator?.onLine===!1?t.addEventListener("online",v,{once:!0}):v(),r=e.getAI(T,{backend:new e.GoogleAIBackend}),s=e.getGenerativeModel(r,{mode:e.InferenceMode.ONLY_ON_DEVICE,onDeviceParams:{createOptions:l}}),i=_}class m extends Error{}async function B(f){let _;try{return await Promise.race([f,new Promise((T,v)=>{_=setTimeout(()=>v(new m("Model activation timed out")),n)})])}finally{clearTimeout(_)}}async function ee(){if(!t.isSecureContext||!t.LanguageModel||typeof t.LanguageModel.availability!="function")return"unavailable";let f=await B(t.LanguageModel.availability(l));return f==="available"?"ready":f==="downloadable"||f==="downloading"?f:"unavailable"}return{async status(f){if(!h(f))return"configurationRequired";try{return await ee()}catch{return"unavailable"}},prepare(f){if(!h(f))return Promise.resolve("configurationRequired");if(!t.isSecureContext||!t.LanguageModel)return Promise.resolve("unavailable");try{return p(f),a||(a=B(s.initializeDeviceModel()).then(()=>(o=!0,"ready")).catch(async _=>{if(o=!1,_ instanceof m)return"unavailable";let T=await ee().catch(()=>"unavailable");return T==="ready"?"unavailable":T}).finally(()=>{a=null})),a}catch{return Promise.resolve("unavailable")}},async generate(f,_,T){if(!o||!r)throw new Error("Initialize the on-device model first");if(typeof f!="string"||!f||c.has(f))throw new Error("A unique request ID is required");if(typeof _!="string"||!_.trim())throw new Error("Prompt is required");let v=typeof T=="string"?JSON.parse(T):T;if(!v||typeof v!="object"||Array.isArray(v))throw new Error("JSON schema is required");let W=new AbortController;c.set(f,W);try{let An=e.getGenerativeModel(r,{mode:e.InferenceMode.ONLY_ON_DEVICE,onDeviceParams:{createOptions:{...l,signal:W.signal},promptOptions:{responseConstraint:v}}}),Tn=new Promise((fi,Cn)=>{W.signal.addEventListener("abort",()=>Cn(W.signal.reason),{once:!0})}),ut=await Promise.race([An.generateContent(_),Tn]);if(W.signal.throwIfAborted(),ut.response.inferenceSource!==e.InferenceSource.ON_DEVICE)throw new Error("Unexpected inference source");let dt=ut.response.text();return JSON.parse(dt),dt}finally{c.delete(f),W.abort()}},cancel(f){c.get(f)?.abort()}}}window.poketmaisterLocalAI=Sn({host:window,sdk:{initializeApp:Ue,initializeAppCheck:en,ReCaptchaEnterpriseProvider:de,getAI:yn,getGenerativeModel:wn,GoogleAIBackend:j,InferenceMode:S,InferenceSource:R}});})();
/*! Bundled license information:

@firebase/util/dist/index.esm.js:
@firebase/util/dist/index.esm.js:
@firebase/util/dist/index.esm.js:
@firebase/util/dist/index.esm.js:
@firebase/util/dist/index.esm.js:
@firebase/util/dist/index.esm.js:
@firebase/util/dist/index.esm.js:
@firebase/util/dist/index.esm.js:
@firebase/util/dist/index.esm.js:
@firebase/util/dist/index.esm.js:
@firebase/logger/dist/esm/index.esm.js:
  (**
   * @license
   * Copyright 2017 Google LLC
   *
   * Licensed under the Apache License, Version 2.0 (the "License");
   * you may not use this file except in compliance with the License.
   * You may obtain a copy of the License at
   *
   *   http://www.apache.org/licenses/LICENSE-2.0
   *
   * Unless required by applicable law or agreed to in writing, software
   * distributed under the License is distributed on an "AS IS" BASIS,
   * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
   * See the License for the specific language governing permissions and
   * limitations under the License.
   *)

@firebase/util/dist/index.esm.js:
  (**
   * @license
   * Copyright 2017 Google LLC
   *
   * Licensed under the Apache License, Version 2.0 (the "License");
   * you may not use this file except in compliance with the License.
   * You may obtain a copy of the License at
   *
   *   http://www.apache.org/licenses/LICENSE-2.0
   *
   * Unless required by applicable law or agreed to in writing, software
   * distributed under the License is distributed on an "AS IS" BASIS,
   * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
   * See the License for the specific language governing permissions and
   * limitations under the License.
   *)
  (**
   * @license
   * Copyright 2022 Google LLC
   *
   * Licensed under the Apache License, Version 2.0 (the "License");
   * you may not use this file except in compliance with the License.
   * You may obtain a copy of the License at
   *
   *   http://www.apache.org/licenses/LICENSE-2.0
   *
   * Unless required by applicable law or agreed to in writing, software
   * distributed under the License is distributed on an "AS IS" BASIS,
   * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
   * See the License for the specific language governing permissions and
   * limitations under the License.
   *)

@firebase/util/dist/index.esm.js:
  (**
   * @license
   * Copyright 2017 Google LLC
   *
   * Licensed under the Apache License, Version 2.0 (the "License");
   * you may not use this file except in compliance with the License.
   * You may obtain a copy of the License at
   *
   *   http://www.apache.org/licenses/LICENSE-2.0
   *
   * Unless required by applicable law or agreed to in writing, software
   * distributed under the License is distributed on an "AS IS" BASIS,
   * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
   * See the License for the specific language governing permissions and
   * limitations under the License.
   *)
  (**
   * @license
   * Copyright 2021 Google LLC
   *
   * Licensed under the Apache License, Version 2.0 (the "License");
   * you may not use this file except in compliance with the License.
   * You may obtain a copy of the License at
   *
   *   http://www.apache.org/licenses/LICENSE-2.0
   *
   * Unless required by applicable law or agreed to in writing, software
   * distributed under the License is distributed on an "AS IS" BASIS,
   * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
   * See the License for the specific language governing permissions and
   * limitations under the License.
   *)

@firebase/util/dist/index.esm.js:
  (**
   * @license
   * Copyright 2022 Google LLC
   *
   * Licensed under the Apache License, Version 2.0 (the "License");
   * you may not use this file except in compliance with the License.
   * You may obtain a copy of the License at
   *
   *   http://www.apache.org/licenses/LICENSE-2.0
   *
   * Unless required by applicable law or agreed to in writing, software
   * distributed under the License is distributed on an "AS IS" BASIS,
   * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
   * See the License for the specific language governing permissions and
   * limitations under the License.
   *)

@firebase/util/dist/index.esm.js:
  (**
   * @license
   * Copyright 2019 Google LLC
   *
   * Licensed under the Apache License, Version 2.0 (the "License");
   * you may not use this file except in compliance with the License.
   * You may obtain a copy of the License at
   *
   *   http://www.apache.org/licenses/LICENSE-2.0
   *
   * Unless required by applicable law or agreed to in writing, software
   * distributed under the License is distributed on an "AS IS" BASIS,
   * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
   * See the License for the specific language governing permissions and
   * limitations under the License.
   *)
  (**
   * @license
   * Copyright 2020 Google LLC
   *
   * Licensed under the Apache License, Version 2.0 (the "License");
   * you may not use this file except in compliance with the License.
   * You may obtain a copy of the License at
   *
   *   http://www.apache.org/licenses/LICENSE-2.0
   *
   * Unless required by applicable law or agreed to in writing, software
   * distributed under the License is distributed on an "AS IS" BASIS,
   * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
   * See the License for the specific language governing permissions and
   * limitations under the License.
   *)

@firebase/util/dist/index.esm.js:
  (**
   * @license
   * Copyright 2021 Google LLC
   *
   * Licensed under the Apache License, Version 2.0 (the "License");
   * you may not use this file except in compliance with the License.
   * You may obtain a copy of the License at
   *
   *   http://www.apache.org/licenses/LICENSE-2.0
   *
   * Unless required by applicable law or agreed to in writing, software
   * distributed under the License is distributed on an "AS IS" BASIS,
   * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
   * See the License for the specific language governing permissions and
   * limitations under the License.
   *)
  (**
   * @license
   * Copyright 2025 Google LLC
   *
   * Licensed under the Apache License, Version 2.0 (the "License");
   * you may not use this file except in compliance with the License.
   * You may obtain a copy of the License at
   *
   *   http://www.apache.org/licenses/LICENSE-2.0
   *
   * Unless required by applicable law or agreed to in writing, software
   * distributed under the License is distributed on an "AS IS" BASIS,
   * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
   * See the License for the specific language governing permissions and
   * limitations under the License.
   *)

@firebase/util/dist/index.esm.js:
@firebase/ai/dist/esm/index.esm.js:
@firebase/ai/dist/esm/index.esm.js:
@firebase/ai/dist/esm/index.esm.js:
@firebase/ai/dist/esm/index.esm.js:
@firebase/ai/dist/esm/index.esm.js:
  (**
   * @license
   * Copyright 2025 Google LLC
   *
   * Licensed under the Apache License, Version 2.0 (the "License");
   * you may not use this file except in compliance with the License.
   * You may obtain a copy of the License at
   *
   *   http://www.apache.org/licenses/LICENSE-2.0
   *
   * Unless required by applicable law or agreed to in writing, software
   * distributed under the License is distributed on an "AS IS" BASIS,
   * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
   * See the License for the specific language governing permissions and
   * limitations under the License.
   *)

@firebase/component/dist/esm/index.esm.js:
@firebase/app/dist/esm/index.esm.js:
@firebase/app/dist/esm/index.esm.js:
@firebase/app/dist/esm/index.esm.js:
  (**
   * @license
   * Copyright 2019 Google LLC
   *
   * Licensed under the Apache License, Version 2.0 (the "License");
   * you may not use this file except in compliance with the License.
   * You may obtain a copy of the License at
   *
   *   http://www.apache.org/licenses/LICENSE-2.0
   *
   * Unless required by applicable law or agreed to in writing, software
   * distributed under the License is distributed on an "AS IS" BASIS,
   * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
   * See the License for the specific language governing permissions and
   * limitations under the License.
   *)

@firebase/app/dist/esm/index.esm.js:
  (**
   * @license
   * Copyright 2019 Google LLC
   *
   * Licensed under the Apache License, Version 2.0 (the "License");
   * you may not use this file except in compliance with the License.
   * You may obtain a copy of the License at
   *
   *   http://www.apache.org/licenses/LICENSE-2.0
   *
   * Unless required by applicable law or agreed to in writing, software
   * distributed under the License is distributed on an "AS IS" BASIS,
   * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
   * See the License for the specific language governing permissions and
   * limitations under the License.
   *)
  (**
   * @license
   * Copyright 2023 Google LLC
   *
   * Licensed under the Apache License, Version 2.0 (the "License");
   * you may not use this file except in compliance with the License.
   * You may obtain a copy of the License at
   *
   *   http://www.apache.org/licenses/LICENSE-2.0
   *
   * Unless required by applicable law or agreed to in writing, software
   * distributed under the License is distributed on an "AS IS" BASIS,
   * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
   * See the License for the specific language governing permissions and
   * limitations under the License.
   *)

@firebase/app/dist/esm/index.esm.js:
  (**
   * @license
   * Copyright 2021 Google LLC
   *
   * Licensed under the Apache License, Version 2.0 (the "License");
   * you may not use this file except in compliance with the License.
   * You may obtain a copy of the License at
   *
   *   http://www.apache.org/licenses/LICENSE-2.0
   *
   * Unless required by applicable law or agreed to in writing, software
   * distributed under the License is distributed on an "AS IS" BASIS,
   * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
   * See the License for the specific language governing permissions and
   * limitations under the License.
   *)
  (**
   * @license
   * Copyright 2019 Google LLC
   *
   * Licensed under the Apache License, Version 2.0 (the "License");
   * you may not use this file except in compliance with the License.
   * You may obtain a copy of the License at
   *
   *   http://www.apache.org/licenses/LICENSE-2.0
   *
   * Unless required by applicable law or agreed to in writing, software
   * distributed under the License is distributed on an "AS IS" BASIS,
   * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
   * See the License for the specific language governing permissions and
   * limitations under the License.
   *)
  (**
   * @license
   * Copyright 2026 Google LLC
   *
   * Licensed under the Apache License, Version 2.0 (the "License");
   * you may not use this file except in compliance with the License.
   * You may obtain a copy of the License at
   *
   *   http://www.apache.org/licenses/LICENSE-2.0
   *
   * Unless required by applicable law or agreed to in writing, software
   * distributed under the License is distributed on an "AS IS" BASIS,
   * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
   * See the License for the specific language governing permissions and
   * limitations under the License.
   *)

@firebase/app-check/dist/esm/index.esm.js:
@firebase/app-check/dist/esm/index.esm.js:
@firebase/app-check/dist/esm/index.esm.js:
@firebase/app-check/dist/esm/index.esm.js:
  (**
   * @license
   * Copyright 2020 Google LLC
   *
   * Licensed under the Apache License, Version 2.0 (the "License");
   * you may not use this file except in compliance with the License.
   * You may obtain a copy of the License at
   *
   *   http://www.apache.org/licenses/LICENSE-2.0
   *
   * Unless required by applicable law or agreed to in writing, software
   * distributed under the License is distributed on an "AS IS" BASIS,
   * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
   * See the License for the specific language governing permissions and
   * limitations under the License.
   *)

@firebase/app-check/dist/esm/index.esm.js:
@firebase/app-check/dist/esm/index.esm.js:
  (**
   * @license
   * Copyright 2021 Google LLC
   *
   * Licensed under the Apache License, Version 2.0 (the "License");
   * you may not use this file except in compliance with the License.
   * You may obtain a copy of the License at
   *
   *   http://www.apache.org/licenses/LICENSE-2.0
   *
   * Unless required by applicable law or agreed to in writing, software
   * distributed under the License is distributed on an "AS IS" BASIS,
   * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
   * See the License for the specific language governing permissions and
   * limitations under the License.
   *)

@firebase/ai/dist/esm/index.esm.js:
@firebase/ai/dist/esm/index.esm.js:
@firebase/ai/dist/esm/index.esm.js:
@firebase/ai/dist/esm/index.esm.js:
@firebase/ai/dist/esm/index.esm.js:
@firebase/ai/dist/esm/index.esm.js:
  (**
   * @license
   * Copyright 2024 Google LLC
   *
   * Licensed under the Apache License, Version 2.0 (the "License");
   * you may not use this file except in compliance with the License.
   * You may obtain a copy of the License at
   *
   *   http://www.apache.org/licenses/LICENSE-2.0
   *
   * Unless required by applicable law or agreed to in writing, software
   * distributed under the License is distributed on an "AS IS" BASIS,
   * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
   * See the License for the specific language governing permissions and
   * limitations under the License.
   *)

@firebase/ai/dist/esm/index.esm.js:
  (**
   * @license
   * Copyright 2024 Google LLC
   *
   * Licensed under the Apache License, Version 2.0 (the "License");
   * you may not use this file except in compliance with the License.
   * You may obtain a copy of the License at
   *
   *   http://www.apache.org/licenses/LICENSE-2.0
   *
   * Unless required by applicable law or agreed to in writing, software
   * distributed under the License is distributed on an "AS IS" BASIS,
   * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
   * See the License for the specific language governing permissions and
   * limitations under the License.
   *)
  (**
   * @license
   * Copyright 2025 Google LLC
   *
   * Licensed under the Apache License, Version 2.0 (the "License");
   * you may not use this file except in compliance with the License.
   * You may obtain a copy of the License at
   *
   *   http://www.apache.org/licenses/LICENSE-2.0
   *
   * Unless required by applicable law or agreed to in writing, software
   * distributed under the License is distributed on an "AS IS" BASIS,
   * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
   * See the License for the specific language governing permissions and
   * limitations under the License.
   *)

@firebase/ai/dist/esm/index.esm.js:
  (**
   * @license
   * Copyright 2025 Google LLC
   *
   * Licensed under the Apache License, Version 2.0 (the "License");
   * you may not use this file except in compliance with the License.
   * You may obtain a copy of the License at
   *
   *   http://www.apache.org/licenses/LICENSE-2.0
   *
   * Unless required by applicable law or agreed to in writing, software
   * distributed under the License is distributed on an "AS IS" BASIS,
   * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
   * See the License for the specific language governing permissions and
   * limitations under the License.
   *)
  (**
   * @license
   * Copyright 2024 Google LLC
   *
   * Licensed under the Apache License, Version 2.0 (the "License");
   * you may not use this file except in compliance with the License.
   * You may obtain a copy of the License at
   *
   *   http://www.apache.org/licenses/LICENSE-2.0
   *
   * Unless required by applicable law or agreed to in writing, software
   * distributed under the License is distributed on an "AS IS" BASIS,
   * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
   * See the License for the specific language governing permissions and
   * limitations under the License.
   *)

@firebase/ai/dist/esm/index.esm.js:
  (**
   * @license
   * Copyright 2026 Google LLC
   *
   * Licensed under the Apache License, Version 2.0 (the "License");
   * you may not use this file except in compliance with the License.
   * You may obtain a copy of the License at
   *
   *   http://www.apache.org/licenses/LICENSE-2.0
   *
   * Unless required by applicable law or agreed to in writing, software
   * distributed under the License is distributed on an "AS IS" BASIS,
   * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
   * See the License for the specific language governing permissions and
   * limitations under the License.
   *)
  (**
   * @license
   * Copyright 2024 Google LLC
   *
   * Licensed under the Apache License, Version 2.0 (the "License");
   * you may not use this file except in compliance with the License.
   * You may obtain a copy of the License at
   *
   *   http://www.apache.org/licenses/LICENSE-2.0
   *
   * Unless required by applicable law or agreed to in writing, software
   * distributed under the License is distributed on an "AS IS" BASIS,
   * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
   * See the License for the specific language governing permissions and
   * limitations under the License.
   *)
  (**
   * @license
   * Copyright 2025 Google LLC
   *
   * Licensed under the Apache License, Version 2.0 (the "License");
   * you may not use this file except in compliance with the License.
   * You may obtain a copy of the License at
   *
   *   http://www.apache.org/licenses/LICENSE-2.0
   *
   * Unless required by applicable law or agreed to in writing, software
   * distributed under the License is distributed on an "AS IS" BASIS,
   * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
   * See the License for the specific language governing permissions and
   * limitations under the License.
   *)

@firebase/ai/dist/esm/index.esm.js:
  (**
   * @license
   * Copyright 2026 Google LLC
   *
   * Licensed under the Apache License, Version 2.0 (the "License");
   * you may not use this file except in compliance with the License.
   * You may obtain a copy of the License at
   *
   *   http://www.apache.org/licenses/LICENSE-2.0
   *
   * Unless required by applicable law or agreed to in writing, software
   * distributed under the License is distributed on an "AS IS" BASIS,
   * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
   * See the License for the specific language governing permissions and
   * limitations under the License.
   *)
*/
