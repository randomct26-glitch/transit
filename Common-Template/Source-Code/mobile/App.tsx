import { StatusBar } from 'expo-status-bar';
import { Ionicons } from '@expo/vector-icons';
import * as SQLite from 'expo-sqlite';
import React, { useEffect, useMemo, useState } from 'react';
import {
  Alert,
  Modal,
  Platform,
  Pressable,
  SafeAreaView,
  ScrollView,
  StyleSheet,
  Text,
  TextInput,
  View,
} from 'react-native';

type Tab = 'Today' | 'Route' | 'Stops' | 'Account';

type Stop = {
  id: number;
  name: string;
  address: string;
  status: 'pending' | 'done';
  position: number;
};

const colors = {
  navy: '#102A43',
  green: '#16A34A',
  lightGreen: '#EAF8EF',
  blueGray: '#627D98',
  border: '#DDE6ED',
  surface: '#FFFFFF',
  background: '#F5F8FA',
  red: '#DC2626',
};

const initialStops: Stop[] = [
  { id: 1, name: 'Aarav Kumar', address: '24 Lake View Road', status: 'pending', position: 1 },
  { id: 2, name: 'Meera Store', address: '88 Market Street', status: 'pending', position: 2 },
  { id: 3, name: 'Nikhil Singh', address: '12 Green Avenue', status: 'done', position: 3 },
];

export default function App() {
  const [tab, setTab] = useState<Tab>('Today');
  const [stops, setStops] = useState<Stop[]>(initialStops);
  const [addOpen, setAddOpen] = useState(false);
  const [name, setName] = useState('');
  const [address, setAddress] = useState('');
  const db = useMemo(
    () => (Platform.OS === 'web' ? null : SQLite.openDatabaseSync('transitzone.db')),
    []
  );

  useEffect(() => {
    if (!db) return;
    db.execSync(
      'CREATE TABLE IF NOT EXISTS stops (id INTEGER PRIMARY KEY AUTOINCREMENT, name TEXT NOT NULL, address TEXT NOT NULL, status TEXT NOT NULL DEFAULT \'pending\', position INTEGER NOT NULL);'
    );
    const saved = db.getAllSync<Stop>('SELECT id, name, address, status, position FROM stops ORDER BY position ASC');
    if (saved.length > 0) {
      setStops(saved);
    } else {
      db.withTransactionSync(() => {
        for (const stop of initialStops) {
          db.runSync(
            'INSERT INTO stops (name, address, status, position) VALUES (?, ?, ?, ?)',
            stop.name,
            stop.address,
            stop.status,
            stop.position
          );
        }
      });
      setStops(db.getAllSync<Stop>('SELECT id, name, address, status, position FROM stops ORDER BY position ASC'));
    }
  }, [db]);

  const saveStop = (stop: Omit<Stop, 'id'>) => {
    const result = db?.runSync(
      'INSERT INTO stops (name, address, status, position) VALUES (?, ?, ?, ?)',
      stop.name,
      stop.address,
      stop.status,
      stop.position
    );
    const id = db ? Number(result?.lastInsertRowId) : Date.now();
    setStops((current) => [
      ...current,
      { ...stop, id },
    ].sort((a, b) => a.position - b.position));
  };

  const toggleStop = (id: number) => {
    setStops((current) =>
      current.map((stop) => {
        if (stop.id !== id) return stop;
        const status = stop.status === 'done' ? 'pending' : 'done';
        db?.runSync('UPDATE stops SET status = ? WHERE id = ?', status, id);
        return { ...stop, status };
      })
    );
  };

  const removeStop = (id: number) => {
    db?.runSync('DELETE FROM stops WHERE id = ?', id);
    setStops((current) => current.filter((stop) => stop.id !== id));
  };

  const addStop = () => {
    if (!name.trim() || !address.trim()) {
      Alert.alert('Missing details', 'Enter a name and address.');
      return;
    }
    saveStop({
      name: name.trim(),
      address: address.trim(),
      status: 'pending',
      position: stops.length + 1,
    });
    setName('');
    setAddress('');
    setAddOpen(false);
  };

  const pendingCount = stops.filter((stop) => stop.status === 'pending').length;
  const doneCount = stops.filter((stop) => stop.status === 'done').length;

  return (
    <SafeAreaView style={styles.safe}>
      <StatusBar style="dark" />
      <View style={styles.header}>
        <View>
          <Text style={styles.brand}>TRANSITZONE</Text>
          <Text style={styles.greeting}>Good morning, Alex</Text>
        </View>
        <Pressable style={styles.avatar} onPress={() => setTab('Account')}>
          <Text style={styles.avatarText}>AK</Text>
        </Pressable>
      </View>

      <ScrollView contentContainerStyle={styles.content} showsVerticalScrollIndicator={false}>
        {tab === 'Today' && (
          <TodayView
            stops={stops}
            pendingCount={pendingCount}
            doneCount={doneCount}
            onAdd={() => setAddOpen(true)}
            onToggle={toggleStop}
            onOpenRoute={() => setTab('Route')}
          />
        )}
        {tab === 'Route' && (
          <RouteView stops={stops} onToggle={toggleStop} onAdd={() => setAddOpen(true)} />
        )}
        {tab === 'Stops' && (
          <StopsView stops={stops} onToggle={toggleStop} onRemove={removeStop} onAdd={() => setAddOpen(true)} />
        )}
        {tab === 'Account' && <AccountView />}
      </ScrollView>

      <View style={styles.tabBar}>
        {([
          ['Today', 'today'],
          ['Route', 'map'],
          ['Stops', 'list'],
          ['Account', 'person'],
        ] as [Tab, keyof typeof Ionicons.glyphMap][]).map(([label, icon]) => (
          <Pressable key={label} style={styles.tabButton} onPress={() => setTab(label)}>
            <Ionicons name={icon} size={22} color={tab === label ? colors.green : colors.blueGray} />
            <Text style={[styles.tabLabel, tab === label && styles.tabLabelActive]}>{label}</Text>
          </Pressable>
        ))}
      </View>

      <Modal visible={addOpen} transparent animationType="fade" onRequestClose={() => setAddOpen(false)}>
        <View style={styles.modalBackdrop}>
          <View style={styles.modalCard}>
            <View style={styles.modalTitleRow}>
              <View>
                <Text style={styles.modalEyebrow}>NEW STOP</Text>
                <Text style={styles.modalTitle}>Add delivery</Text>
              </View>
              <Pressable onPress={() => setAddOpen(false)} hitSlop={10}>
                <Ionicons name="close" size={24} color={colors.navy} />
              </Pressable>
            </View>
            <Text style={styles.inputLabel}>Customer name</Text>
            <TextInput
              value={name}
              onChangeText={setName}
              placeholder="e.g. Aarav Kumar"
              placeholderTextColor="#9FB3C8"
              style={styles.input}
            />
            <Text style={styles.inputLabel}>Address</Text>
            <TextInput
              value={address}
              onChangeText={setAddress}
              placeholder="Street, area or postal code"
              placeholderTextColor="#9FB3C8"
              style={[styles.input, styles.textArea]}
              multiline
            />
            <Pressable style={styles.primaryButton} onPress={addStop}>
              <Ionicons name="add" size={20} color="#FFFFFF" />
              <Text style={styles.primaryButtonText}>Add stop</Text>
            </Pressable>
          </View>
        </View>
      </Modal>
    </SafeAreaView>
  );
}

function TodayView({
  stops,
  pendingCount,
  doneCount,
  onAdd,
  onToggle,
  onOpenRoute,
}: {
  stops: Stop[];
  pendingCount: number;
  doneCount: number;
  onAdd: () => void;
  onToggle: (id: number) => void;
  onOpenRoute: () => void;
}) {
  return (
    <>
      <View style={styles.pageTitleRow}>
        <View>
          <Text style={styles.pageEyebrow}>TODAY</Text>
          <Text style={styles.pageTitle}>Route overview</Text>
        </View>
        <Pressable style={styles.iconButton} onPress={onAdd}>
          <Ionicons name="add" size={24} color={colors.navy} />
        </Pressable>
      </View>

      <View style={styles.progressCard}>
        <View>
          <Text style={styles.progressValue}>{doneCount}/{stops.length}</Text>
          <Text style={styles.progressLabel}>deliveries completed</Text>
        </View>
        <View style={styles.progressRing}>
          <Text style={styles.progressPercent}>
            {stops.length ? Math.round((doneCount / stops.length) * 100) : 0}%
          </Text>
        </View>
      </View>

      <View style={styles.statsRow}>
        <Metric icon="navigate" label="Stops left" value={String(pendingCount)} />
        <Metric icon="time" label="Est. time" value="2h 15m" />
        <Metric icon="speedometer" label="Distance" value="18 km" />
      </View>

      <View style={styles.sectionHeader}>
        <Text style={styles.sectionTitle}>Next deliveries</Text>
        <Pressable onPress={onOpenRoute}>
          <Text style={styles.linkText}>View route</Text>
        </Pressable>
      </View>

      {stops.slice(0, 4).map((stop, index) => (
        <DeliveryRow key={stop.id} stop={stop} index={index} onToggle={onToggle} />
      ))}
    </>
  );
}

function Metric({ icon, label, value }: { icon: keyof typeof Ionicons.glyphMap; label: string; value: string }) {
  return (
    <View style={styles.metricCard}>
      <Ionicons name={icon} size={18} color={colors.green} />
      <Text style={styles.metricValue}>{value}</Text>
      <Text style={styles.metricLabel}>{label}</Text>
    </View>
  );
}

function DeliveryRow({
  stop,
  index,
  onToggle,
}: {
  stop: Stop;
  index: number;
  onToggle: (id: number) => void;
}) {
  return (
    <View style={[styles.deliveryRow, stop.status === 'done' && styles.deliveryDone]}>
      <View style={[styles.stopNumber, stop.status === 'done' && styles.stopNumberDone]}>
        {stop.status === 'done' ? (
          <Ionicons name="checkmark" size={16} color="#FFFFFF" />
        ) : (
          <Text style={styles.stopNumberText}>{index + 1}</Text>
        )}
      </View>
      <View style={styles.deliveryInfo}>
        <Text style={[styles.deliveryName, stop.status === 'done' && styles.deliveryNameDone]}>{stop.name}</Text>
        <Text style={styles.deliveryAddress}>{stop.address}</Text>
      </View>
      <Pressable style={styles.checkButton} onPress={() => onToggle(stop.id)} hitSlop={8}>
        <Ionicons
          name={stop.status === 'done' ? 'checkmark-circle' : 'ellipse-outline'}
          size={26}
          color={stop.status === 'done' ? colors.green : '#AFC0CF'}
        />
      </Pressable>
    </View>
  );
}

function RouteView({
  stops,
  onToggle,
  onAdd,
}: {
  stops: Stop[];
  onToggle: (id: number) => void;
  onAdd: () => void;
}) {
  return (
    <>
      <View style={styles.pageTitleRow}>
        <View>
          <Text style={styles.pageEyebrow}>OPTIMIZED ROUTE</Text>
          <Text style={styles.pageTitle}>Today’s run</Text>
        </View>
        <Pressable style={styles.iconButton} onPress={onAdd}>
          <Ionicons name="add" size={24} color={colors.navy} />
        </Pressable>
      </View>
      <View style={styles.routeMap}>
        <View style={styles.routeGrid}>
          {[0, 1, 2, 3, 4].map((line) => (
            <View key={line} style={[styles.gridLine, { top: 18 + line * 26 }]} />
          ))}
        </View>
        {stops.slice(0, 5).map((stop, index) => (
          <View
            key={stop.id}
            style={[
              styles.mapPin,
              {
                left: 28 + (index % 3) * 92,
                top: 25 + (index % 2) * 72,
              },
            ]}
          >
            <Text style={styles.mapPinText}>{index + 1}</Text>
          </View>
        ))}
        <View style={styles.routeBadge}>
          <Ionicons name="navigate" size={16} color="#FFFFFF" />
          <Text style={styles.routeBadgeText}>Start</Text>
        </View>
      </View>
      <View style={styles.routeSummary}>
        <View>
          <Text style={styles.routeSummaryValue}>{stops.length}</Text>
          <Text style={styles.routeSummaryLabel}>stops</Text>
        </View>
        <View style={styles.routeDivider} />
        <View>
          <Text style={styles.routeSummaryValue}>18 km</Text>
          <Text style={styles.routeSummaryLabel}>distance</Text>
        </View>
        <View style={styles.routeDivider} />
        <View>
          <Text style={styles.routeSummaryValue}>2h 15m</Text>
          <Text style={styles.routeSummaryLabel}>estimated</Text>
        </View>
      </View>
      <Text style={[styles.sectionTitle, { marginTop: 22, marginBottom: 10 }]}>Stop sequence</Text>
      {stops.map((stop, index) => (
        <DeliveryRow key={stop.id} stop={stop} index={index} onToggle={onToggle} />
      ))}
    </>
  );
}

function StopsView({
  stops,
  onToggle,
  onRemove,
  onAdd,
}: {
  stops: Stop[];
  onToggle: (id: number) => void;
  onRemove: (id: number) => void;
  onAdd: () => void;
}) {
  return (
    <>
      <View style={styles.pageTitleRow}>
        <View>
          <Text style={styles.pageEyebrow}>ALL STOPS</Text>
          <Text style={styles.pageTitle}>Deliveries</Text>
        </View>
        <Pressable style={styles.iconButton} onPress={onAdd}>
          <Ionicons name="add" size={24} color={colors.navy} />
        </Pressable>
      </View>
      {stops.length === 0 ? (
        <View style={styles.emptyState}>
          <Ionicons name="list-outline" size={44} color={colors.border} />
          <Text style={styles.emptyTitle}>No stops yet</Text>
          <Text style={styles.emptyText}>Add a delivery to start today’s route.</Text>
          <Pressable style={styles.primaryButton} onPress={onAdd}>
            <Ionicons name="add" size={20} color="#FFFFFF" />
            <Text style={styles.primaryButtonText}>Add first stop</Text>
          </Pressable>
        </View>
      ) : (
        stops.map((stop, index) => (
          <View key={stop.id} style={styles.stopManageRow}>
            <DeliveryRow stop={stop} index={index} onToggle={onToggle} />
            <Pressable
              style={styles.deleteButton}
              onPress={() =>
                Alert.alert('Remove stop?', `Remove ${stop.name} from today’s route?`, [
                  { text: 'Cancel', style: 'cancel' },
                  { text: 'Remove', style: 'destructive', onPress: () => onRemove(stop.id) },
                ])
              }
            >
              <Ionicons name="trash-outline" size={18} color={colors.red} />
            </Pressable>
          </View>
        ))
      )}
    </>
  );
}

function AccountView() {
  return (
    <>
      <Text style={[styles.pageEyebrow, { marginTop: 4 }]}>ACCOUNT</Text>
      <Text style={styles.pageTitle}>Profile & settings</Text>
      <View style={styles.profileCard}>
        <View style={[styles.avatar, { width: 64, height: 64 }]}>
          <Text style={[styles.avatarText, { fontSize: 20 }]}>AK</Text>
        </View>
        <View>
          <Text style={styles.profileName}>Alex Kumar</Text>
          <Text style={styles.profileRole}>Delivery partner</Text>
        </View>
      </View>
      {[
        ['Sync status', 'Local data is saved'],
        ['Vehicle', 'Motorbike'],
        ['Working area', 'Central Zone'],
      ].map(([label, value]) => (
        <View key={label} style={styles.settingRow}>
          <Text style={styles.settingLabel}>{label}</Text>
          <Text style={styles.settingValue}>{value}</Text>
        </View>
      ))}
    </>
  );
}

const styles = StyleSheet.create({
  safe: { flex: 1, backgroundColor: colors.background },
  header: {
    height: 86,
    paddingHorizontal: 20,
    paddingTop: 16,
    flexDirection: 'row',
    justifyContent: 'space-between',
    alignItems: 'center',
    backgroundColor: colors.surface,
  },
  brand: { color: colors.green, fontSize: 12, fontWeight: '800', letterSpacing: 1.4 },
  greeting: { color: colors.navy, fontSize: 17, fontWeight: '700', marginTop: 4 },
  avatar: {
    width: 42,
    height: 42,
    borderRadius: 21,
    backgroundColor: colors.navy,
    justifyContent: 'center',
    alignItems: 'center',
  },
  avatarText: { color: '#FFFFFF', fontWeight: '800' },
  content: { paddingHorizontal: 20, paddingTop: 18, paddingBottom: 30 },
  pageTitleRow: { flexDirection: 'row', justifyContent: 'space-between', alignItems: 'center', marginBottom: 16 },
  pageEyebrow: { color: colors.green, fontSize: 11, fontWeight: '800', letterSpacing: 1.2 },
  pageTitle: { color: colors.navy, fontSize: 24, fontWeight: '800', marginTop: 3 },
  iconButton: {
    width: 44,
    height: 44,
    borderRadius: 12,
    backgroundColor: '#FFFFFF',
    justifyContent: 'center',
    alignItems: 'center',
    borderWidth: 1,
    borderColor: colors.border,
  },
  progressCard: {
    height: 130,
    borderRadius: 18,
    backgroundColor: colors.navy,
    padding: 22,
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'space-between',
  },
  progressValue: { color: '#FFFFFF', fontSize: 32, fontWeight: '800' },
  progressLabel: { color: '#D9E2EC', marginTop: 4, fontSize: 13 },
  progressRing: {
    width: 78,
    height: 78,
    borderRadius: 39,
    borderWidth: 8,
    borderColor: colors.green,
    justifyContent: 'center',
    alignItems: 'center',
  },
  progressPercent: { color: '#FFFFFF', fontWeight: '800', fontSize: 16 },
  statsRow: { flexDirection: 'row', gap: 8, marginTop: 10 },
  metricCard: {
    flex: 1,
    minHeight: 96,
    borderRadius: 14,
    backgroundColor: '#FFFFFF',
    borderWidth: 1,
    borderColor: colors.border,
    padding: 12,
  },
  metricValue: { color: colors.navy, fontWeight: '800', fontSize: 16, marginTop: 8 },
  metricLabel: { color: colors.blueGray, fontSize: 11, marginTop: 3 },
  sectionHeader: { flexDirection: 'row', justifyContent: 'space-between', alignItems: 'center', marginTop: 22, marginBottom: 10 },
  sectionTitle: { color: colors.navy, fontSize: 17, fontWeight: '800' },
  linkText: { color: colors.green, fontWeight: '700', fontSize: 13 },
  deliveryRow: {
    minHeight: 74,
    borderRadius: 14,
    backgroundColor: '#FFFFFF',
    borderWidth: 1,
    borderColor: colors.border,
    flexDirection: 'row',
    alignItems: 'center',
    paddingHorizontal: 12,
    marginBottom: 8,
  },
  deliveryDone: { backgroundColor: '#F7FBF8' },
  stopNumber: {
    width: 34,
    height: 34,
    borderRadius: 17,
    backgroundColor: colors.lightGreen,
    justifyContent: 'center',
    alignItems: 'center',
  },
  stopNumberDone: { backgroundColor: colors.green },
  stopNumberText: { color: colors.green, fontWeight: '800' },
  deliveryInfo: { flex: 1, marginLeft: 12 },
  deliveryName: { color: colors.navy, fontWeight: '800', fontSize: 14 },
  deliveryNameDone: { color: colors.blueGray, textDecorationLine: 'line-through' },
  deliveryAddress: { color: colors.blueGray, fontSize: 12, marginTop: 4 },
  checkButton: { paddingLeft: 8 },
  tabBar: {
    height: 72,
    backgroundColor: '#FFFFFF',
    borderTopWidth: 1,
    borderTopColor: colors.border,
    flexDirection: 'row',
  },
  tabButton: { flex: 1, justifyContent: 'center', alignItems: 'center' },
  tabLabel: { color: colors.blueGray, fontSize: 11, marginTop: 4 },
  tabLabelActive: { color: colors.green, fontWeight: '800' },
  modalBackdrop: { flex: 1, backgroundColor: 'rgba(16,42,67,0.48)', justifyContent: 'flex-end' },
  modalCard: {
    backgroundColor: '#FFFFFF',
    borderTopLeftRadius: 24,
    borderTopRightRadius: 24,
    padding: 22,
    paddingBottom: 34,
  },
  modalTitleRow: { flexDirection: 'row', justifyContent: 'space-between', alignItems: 'center', marginBottom: 18 },
  modalEyebrow: { color: colors.green, fontSize: 10, fontWeight: '800', letterSpacing: 1.2 },
  modalTitle: { color: colors.navy, fontSize: 22, fontWeight: '800', marginTop: 3 },
  inputLabel: { color: colors.navy, fontSize: 13, fontWeight: '700', marginBottom: 7, marginTop: 10 },
  input: {
    height: 52,
    borderRadius: 12,
    borderWidth: 1,
    borderColor: colors.border,
    backgroundColor: '#FBFCFD',
    paddingHorizontal: 14,
    color: colors.navy,
  },
  textArea: { height: 82, paddingTop: 14, textAlignVertical: 'top' },
  primaryButton: {
    height: 52,
    borderRadius: 12,
    backgroundColor: colors.green,
    justifyContent: 'center',
    alignItems: 'center',
    flexDirection: 'row',
    gap: 8,
    marginTop: 18,
  },
  primaryButtonText: { color: '#FFFFFF', fontSize: 15, fontWeight: '800' },
  routeMap: {
    height: 190,
    borderRadius: 18,
    backgroundColor: '#EAF3F4',
    overflow: 'hidden',
  },
  routeGrid: { ...StyleSheet.absoluteFill },
  gridLine: { position: 'absolute', left: 0, right: 0, height: 1, backgroundColor: '#D6E5E7' },
  mapPin: {
    position: 'absolute',
    width: 34,
    height: 34,
    borderRadius: 17,
    backgroundColor: colors.navy,
    borderWidth: 3,
    borderColor: '#FFFFFF',
    justifyContent: 'center',
    alignItems: 'center',
  },
  mapPinText: { color: '#FFFFFF', fontWeight: '800', fontSize: 12 },
  routeBadge: {
    position: 'absolute',
    left: 14,
    bottom: 14,
    height: 34,
    borderRadius: 17,
    backgroundColor: colors.green,
    paddingHorizontal: 12,
    flexDirection: 'row',
    alignItems: 'center',
    gap: 5,
  },
  routeBadgeText: { color: '#FFFFFF', fontWeight: '800', fontSize: 12 },
  routeSummary: {
    height: 82,
    borderRadius: 14,
    backgroundColor: '#FFFFFF',
    borderWidth: 1,
    borderColor: colors.border,
    flexDirection: 'row',
    justifyContent: 'space-around',
    alignItems: 'center',
    marginTop: 10,
  },
  routeSummaryValue: { color: colors.navy, fontWeight: '800', fontSize: 15, textAlign: 'center' },
  routeSummaryLabel: { color: colors.blueGray, fontSize: 11, marginTop: 4, textAlign: 'center' },
  routeDivider: { width: 1, height: 38, backgroundColor: colors.border },
  stopManageRow: { position: 'relative', paddingRight: 38 },
  deleteButton: {
    position: 'absolute',
    right: 0,
    top: 22,
    width: 32,
    height: 32,
    borderRadius: 16,
    backgroundColor: '#FFF1F2',
    justifyContent: 'center',
    alignItems: 'center',
  },
  emptyState: { alignItems: 'center', paddingTop: 70 },
  emptyTitle: { color: colors.navy, fontSize: 18, fontWeight: '800', marginTop: 12 },
  emptyText: { color: colors.blueGray, fontSize: 13, marginTop: 6, marginBottom: 4 },
  profileCard: {
    height: 100,
    borderRadius: 16,
    backgroundColor: '#FFFFFF',
    borderWidth: 1,
    borderColor: colors.border,
    flexDirection: 'row',
    alignItems: 'center',
    paddingHorizontal: 18,
    gap: 14,
    marginTop: 14,
  },
  profileName: { color: colors.navy, fontSize: 18, fontWeight: '800' },
  profileRole: { color: colors.blueGray, fontSize: 13, marginTop: 4 },
  settingRow: {
    height: 58,
    borderBottomWidth: 1,
    borderBottomColor: colors.border,
    flexDirection: 'row',
    justifyContent: 'space-between',
    alignItems: 'center',
  },
  settingLabel: { color: colors.navy, fontWeight: '700', fontSize: 13 },
  settingValue: { color: colors.blueGray, fontSize: 12 },
});
