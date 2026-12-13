import "./ScenicBackground.css";

function PixelLandscape({ name, className }: { name: string; className: string }) {
  const trees = [[70, 360, 1.3], [160, 330, .8], [310, 390, 1.1], [500, 330, .65], [1180, 360, .85], [1300, 320, 1.2], [1460, 360, 1.5], [1550, 290, .9]];
  const houses = [[210, 340, .8], [1100, 325, .75], [1210, 390, 1]];
  return <svg className={className} viewBox="0 0 1600 540" preserveAspectRatio="xMidYMid slice" focusable="false">
    <defs>
      <linearGradient id={`${name}-sky`} x1="0" y1="0" x2="0" y2="1"><stop stopColor="var(--scene-sky)" /><stop offset="1" stopColor="var(--canvas)" /></linearGradient>
      <symbol id={`${name}-tree`} viewBox="0 0 100 150">
        <path d="M40 90H60V150H40Z" fill="var(--scene-trunk)" />
        <path d="M40 0H60V10H70V30H80V50H90V70H100V100H80V110H20V100H0V70H10V50H20V30H30V10H40Z" fill="var(--scene-tree)" />
        <path d="M40 10H50V30H40V50H30V70H20V90H10V70H20V50H30V30H40Z M40 60H60V70H80V80H60V90H40Z" fill="var(--scene-tree-light)" />
      </symbol>
      <symbol id={`${name}-house`} viewBox="0 0 140 120">
        <path d="M20 50H120V120H20Z" fill="var(--scene-house)" />
        <path d="M40 10H100V20H110V30H120V40H130V50H140V60H0V50H10V40H20V30H30V20H40Z" fill="var(--scene-roof)" />
        <path d="M30 70H60V100H30Z" fill="var(--scene-window)" /><path d="M80 70H100V120H80Z M40 70H45V100H40Z M30 80H60V85H30Z" fill="var(--scene-trunk)" />
        <path d="M20 110H70V120H20Z" fill="var(--scene-earth)" />
      </symbol>
    </defs>
    <path d="M0 0H1600V540H0Z" fill={`url(#${name}-sky)`} />
    <g className="scenic-day" fill="#eed3a6"><path d="M1180 50H1220V60H1230V100H1220V110H1180V100H1170V60H1180Z" /></g>
    <g className="scenic-night" fill="#e4cfa2"><path d="M1180 40H1210V50H1200V80H1210V90H1230V100H1190V90H1180V80H1170V50H1180Z" />{[[130,70],[440,45],[860,95],[1060,25],[1430,65],[1530,120]].map(([x,y]) => <path key={x} d={`M${x} ${y}h6v-6h6v6h6v6h-6v6h-6v-6h-6Z`} />)}</g>
    <g fill="var(--scene-cloud)" opacity=".75"><path d="M70 90H110V80H170V90H200V100H230V110H70Z M470 120H500V100H550V110H590V120H620V130H470Z M1280 150H1320V130H1390V140H1420V150H1470V160H1280Z" /></g>
    <path d="M0 270H80V250H150V240H210V220H280V210H340V180H390V160H440V140H480V120H520V150H560V180H620V200H680V240H750V280H850V310H0Z" fill="var(--scene-haze)" />
    <path d="M380 340H450V320H510V300H570V270H620V250H670V220H710V190H750V150H780V120H800V90H820V70H840V90H860V130H890V170H920V210H970V250H1040V290H1110V320H1200V350Z" fill="var(--scene-mountain)" />
    <path d="M820 70H840V90H860V130H890V170H920V210H970V250H1040V290H1110V320H930V300H900V260H880V230H860V200H840V160H820V140H800V120H810V100H820Z" fill="var(--scene-ridge)" opacity=".65" />
    <path d="M0 320H80V300H160V290H240V300H310V320H430V340H560V350H700V370H850V360H1020V330H1100V310H1200V280H1300V260H1390V270H1480V250H1600V540H0Z" fill="var(--scene-forest)" />
    <path d="M0 390H190V380H380V370H610V380H840V390H1050V370H1260V350H1430V340H1600V540H0Z" fill="var(--scene-field)" />
    <path d="M0 400H190V390H380V380H610V390H840V400H1050V380H1260V360H1430V350H1600V360H1430V370H1260V390H1050V410H840V400H610V390H380V400H190V410H0Z M0 450H220V440H440V430H680V440H920V450H1160V430H1380V410H1600V420H1380V440H1160V460H920V450H680V440H440V450H220V460H0Z M0 500H230V490H480V480H740V490H1000V500H1260V480H1450V460H1600V470H1450V490H1260V510H1000V500H740V490H480V500H230V510H0Z" fill="var(--scene-field-light)" />
    <path d="M0 410H190V400H380V390H610V400H840V410H1050V390H1260V370H1430V360H1600V370H1430V380H1260V400H1050V420H840V410H610V400H380V410H190V420H0Z M0 460H220V450H440V440H680V450H920V460H1160V440H1380V420H1600V430H1380V450H1160V470H920V460H680V450H440V460H220V470H0Z" fill="var(--scene-earth)" />
    <path d="M780 380H800V410H840V440H880V470H920V510H970V540H860V510H830V480H810V450H790V420H770V400H780Z" fill="var(--scene-water)" />
    {houses.map(([x,y,scale]) => <use key={x} href={`#${name}-house`} x={x} y={y} width={140*scale} height={120*scale} />)}
    {trees.map(([x,y,scale]) => <use key={x} href={`#${name}-tree`} x={x} y={y-100*scale} width={100*scale} height={150*scale} />)}
    <g fill="var(--scene-tree-light)"><path d="M0 500H40V480H80V490H120V510H150V540H0Z M1370 520H1410V500H1450V480H1510V500H1560V490H1600V540H1370Z" /></g>
  </svg>;
}

export function ScenicHeroEdge() {
  return <svg className="scenic-hero-edge" viewBox="0 0 1600 120" preserveAspectRatio="none" aria-hidden="true" focusable="false">
    <path d="M0 40H80V30H160V50H240V40H340V60H460V50H590V70H750V60H920V40H1040V30H1160V50H1300V20H1420V40H1510V30H1600V120H0Z" fill="var(--scene-ridge)" opacity=".65" />
    <path d="M0 70H120V60H230V80H350V70H500V90H680V80H850V70H1000V60H1120V80H1280V50H1410V70H1510V60H1600V120H0Z" fill="var(--scene-forest)" />
    <path d="M0 100H150V90H260V100H410V90H570V110H750V100H950V90H1100V100H1260V80H1400V90H1510V100H1600V120H0Z" fill="var(--canvas)" />
  </svg>;
}

export default function ScenicBackground({ compact = false }: { compact?: boolean }) {
  return <div className={`scenic-background${compact ? " scenic-background-compact" : ""}`} aria-hidden="true" inert>
    <PixelLandscape name="scenery-top" className="scenic-landscape scenic-landscape-top" />
    {!compact && <PixelLandscape name="scenery-middle" className="scenic-landscape scenic-landscape-middle" />}
    <PixelLandscape name="scenery-bottom" className="scenic-landscape scenic-landscape-bottom" />
  </div>;
}
