const monitoringAreas = [
  {id: 'merapi-sleman', name: 'Lereng Merapi', location: 'Sleman, DI Yogyakarta', tone: 'merapi'},
  {id: 'semeru-lumajang', name: 'Lereng Semeru', location: 'Lumajang, Jawa Timur', tone: 'semeru'},
  {id: 'marapi-agam', name: 'Lereng Marapi', location: 'Agam, Sumatera Barat', tone: 'marapi'}
];
const monitoringAreaKey = 'wero-preview-monitoring-region';

function getSavedMonitoringArea() {
  try {
    const id = localStorage.getItem(monitoringAreaKey);
    return monitoringAreas.find(area => area.id === id);
  } catch {
    return undefined;
  }
}
