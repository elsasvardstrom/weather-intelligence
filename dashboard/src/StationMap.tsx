import { useEffect, useRef } from 'react';
import L from 'leaflet';
import 'leaflet/dist/leaflet.css';
import { environments, type Station } from './study';

export default function StationMap({ stations, selected, onSelect }: {
  stations: Station[]; selected: number; onSelect: (id: number) => void;
}) {
  const element = useRef<HTMLDivElement>(null);
  const map = useRef<L.Map | null>(null);
  const markers = useRef<L.LayerGroup | null>(null);

  useEffect(() => {
    const instance = L.map(element.current!, { scrollWheelZoom: false, zoomAnimation: false, fadeAnimation: false }).setView([62.7, 17.8], 5);
    L.tileLayer('https://tile.openstreetmap.org/{z}/{x}/{y}.png', {
      attribution: '&copy; <a href="https://www.openstreetmap.org/copyright">OpenStreetMap</a> contributors',
      maxZoom: 19,
    }).addTo(instance);
    map.current = instance;
    markers.current = L.layerGroup().addTo(instance);
    const resize = new ResizeObserver(() => instance.invalidateSize({ pan: false }));
    resize.observe(element.current!);
    return () => { resize.disconnect(); instance.remove(); };
  }, []);

  useEffect(() => {
    if (stations.length) map.current?.fitBounds(
      L.latLngBounds(stations.map(station => [station.lat, station.lon])),
      { padding: [34, 35], maxZoom: 8, animate: false },
    );
  }, [stations]);

  useEffect(() => {
    const layer = markers.current!;
    layer.clearLayers();
    for (const station of stations) {
      const label = document.createElement('span');
      label.textContent = station.name;
      L.circleMarker([station.lat, station.lon], {
        radius: station.id === selected ? 10 : 6,
        fillColor: environments[station.environment], fillOpacity: 1, color: '#fff', weight: 2,
      }).bindTooltip(label).on('click', () => onSelect(station.id)).addTo(layer);
    }
  }, [stations, selected, onSelect]);

  return <div ref={element} className="map" role="region" aria-label="Map of Swedish study stations" />;
}
