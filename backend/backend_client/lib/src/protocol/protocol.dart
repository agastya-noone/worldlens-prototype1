/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member
// ignore_for_file: dead_code, unnecessary_type_check

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:backend_client/src/protocol/discovered_place.dart' as _i6dcurkn;
import 'package:serverpod_auth_core_client/serverpod_auth_core_client.dart'
    as _iacc;
import 'package:serverpod_auth_idp_client/serverpod_auth_idp_client.dart'
    as _iaic;
import 'package:serverpod_client/serverpod_client.dart' as _isc;
import 'campus_events_sync_summary.dart' as _ivclelu9;
import 'discovered_place.dart' as _i1ppjl8j;
import 'external_event_cache.dart' as _imhmmzbr;
import 'external_venue_cache.dart' as _iqrdcaon;
import 'greetings/greeting.dart' as _izw8z7ou;
import 'online_review.dart' as _i7dqquud;
import 'online_reviews_response.dart' as _iyyiz9gk;
import 'review_aggregate.dart' as _iyppa3e6;
import 'review_submission_result.dart' as _i4ihhays;
import 'sourced_review.dart' as _ihz4oik8;
import 'venue.dart' as _in4rmfby;
import 'venue_event.dart' as _i40f1a7v;
import 'venue_event_sync_result.dart' as _irph9jvr;
import 'venue_intelligence.dart' as _ikojze8w;
import 'venue_offer.dart' as _iiebe2f9;
import 'venue_resolution_result.dart' as _iv4irqfa;
import 'venue_review.dart' as _i9igsiio;
export 'campus_events_sync_summary.dart';
export 'discovered_place.dart';
export 'external_event_cache.dart';
export 'external_venue_cache.dart';
export 'greetings/greeting.dart';
export 'online_review.dart';
export 'online_reviews_response.dart';
export 'review_aggregate.dart';
export 'review_submission_result.dart';
export 'sourced_review.dart';
export 'venue.dart';
export 'venue_event.dart';
export 'venue_event_sync_result.dart';
export 'venue_intelligence.dart';
export 'venue_offer.dart';
export 'venue_resolution_result.dart';
export 'venue_review.dart';
export 'client.dart';

class Protocol extends _isc.SerializationManager
    implements _isc.ProtocolDeserializationProvider {
  Protocol._();

  factory Protocol() => _instance;

  static final Protocol _instance = Protocol._().._registerHostProtocols();

  @override
  _isc.ProtocolDeserialization get deserializationMetadata =>
      _isc.ProtocolDeserialization.cached(
        this,
        types: const [
          _isc.getType<_ivclelu9.CampusEventsSyncSummary>,
          _isc.getType<_i1ppjl8j.DiscoveredPlace>,
          _isc.getType<_imhmmzbr.ExternalEventCache>,
          _isc.getType<_iqrdcaon.ExternalVenueCache>,
          _isc.getType<_izw8z7ou.Greeting>,
          _isc.getType<_i7dqquud.OnlineReview>,
          _isc.getType<_iyyiz9gk.OnlineReviewsResponse>,
          _isc.getType<_iyppa3e6.ReviewAggregate>,
          _isc.getType<_i4ihhays.ReviewSubmissionResult>,
          _isc.getType<_ihz4oik8.SourcedReview>,
          _isc.getType<_in4rmfby.Venue>,
          _isc.getType<_i40f1a7v.VenueEvent>,
          _isc.getType<_irph9jvr.VenueEventSyncResult>,
          _isc.getType<_ikojze8w.VenueIntelligence>,
          _isc.getType<_iiebe2f9.VenueOffer>,
          _isc.getType<_iv4irqfa.VenueResolutionResult>,
          _isc.getType<_i9igsiio.VenueReview>,
          _isc.getType<_ivclelu9.CampusEventsSyncSummary?>,
          _isc.getType<_i1ppjl8j.DiscoveredPlace?>,
          _isc.getType<_imhmmzbr.ExternalEventCache?>,
          _isc.getType<_iqrdcaon.ExternalVenueCache?>,
          _isc.getType<_izw8z7ou.Greeting?>,
          _isc.getType<_i7dqquud.OnlineReview?>,
          _isc.getType<_iyyiz9gk.OnlineReviewsResponse?>,
          _isc.getType<_iyppa3e6.ReviewAggregate?>,
          _isc.getType<_i4ihhays.ReviewSubmissionResult?>,
          _isc.getType<_ihz4oik8.SourcedReview?>,
          _isc.getType<_in4rmfby.Venue?>,
          _isc.getType<_i40f1a7v.VenueEvent?>,
          _isc.getType<_irph9jvr.VenueEventSyncResult?>,
          _isc.getType<_ikojze8w.VenueIntelligence?>,
          _isc.getType<_iiebe2f9.VenueOffer?>,
          _isc.getType<_iv4irqfa.VenueResolutionResult?>,
          _isc.getType<_i9igsiio.VenueReview?>,
          _isc.getType<List<_irph9jvr.VenueEventSyncResult>>,
          _isc.getType<List<_i7dqquud.OnlineReview>>,
          _isc.getType<List<_i9igsiio.VenueReview>>,
          _isc.getType<List<String>>,
          _isc.getType<List<_i40f1a7v.VenueEvent>>,
          _isc.getType<List<_iiebe2f9.VenueOffer>>,
          _isc.getType<List<_ihz4oik8.SourcedReview>>,
          _isc.getType<List<_ihz4oik8.SourcedReview>?>,
          _isc.getType<List<_i6dcurkn.DiscoveredPlace>>,
        ],
        modules: const [
          _iaic.Protocol.new,
          _iacc.Protocol.new,
        ],
        classNames: const [
          'CampusEventsSyncSummary',
          'DiscoveredPlace',
          'ExternalEventCache',
          'ExternalVenueCache',
          'Greeting',
          'OnlineReview',
          'OnlineReviewsResponse',
          'ReviewAggregate',
          'ReviewSubmissionResult',
          'SourcedReview',
          'Venue',
          'VenueEvent',
          'VenueEventSyncResult',
          'VenueIntelligence',
          'VenueOffer',
          'VenueResolutionResult',
          'VenueReview',
        ],
      );

  static String? getClassNameFromObjectJson(dynamic data) =>
      _isc.ProtocolDeserialization.readClassName(data);

  @override
  T deserialize<T>(
    dynamic data, [
    Type? t,
  ]) {
    t ??= T;
    final rawDataClassName = _isc.ProtocolDeserialization.readClassName(data);
    final dataClassName = rawDataClassName;
    if (dataClassName != null && dataClassName != getClassNameForType(t)) {
      try {
        return deserializeByClassName({
          'className': dataClassName,
          'data': data,
        });
      } on _isc.DeserializationClassNameNotFoundException catch (_) {
        // If the className is not recognized (e.g., older client receiving
        // data with a new subtype), fall back to deserializing without the
        // className, using the expected type T.
      }
    }

    if (t == _ivclelu9.CampusEventsSyncSummary) {
      return _ivclelu9.CampusEventsSyncSummary.fromJson(data) as T;
    }
    if (t == _i1ppjl8j.DiscoveredPlace) {
      return _i1ppjl8j.DiscoveredPlace.fromJson(data) as T;
    }
    if (t == _imhmmzbr.ExternalEventCache) {
      return _imhmmzbr.ExternalEventCache.fromJson(data) as T;
    }
    if (t == _iqrdcaon.ExternalVenueCache) {
      return _iqrdcaon.ExternalVenueCache.fromJson(data) as T;
    }
    if (t == _izw8z7ou.Greeting) {
      return _izw8z7ou.Greeting.fromJson(data) as T;
    }
    if (t == _i7dqquud.OnlineReview) {
      return _i7dqquud.OnlineReview.fromJson(data) as T;
    }
    if (t == _iyyiz9gk.OnlineReviewsResponse) {
      return _iyyiz9gk.OnlineReviewsResponse.fromJson(data) as T;
    }
    if (t == _iyppa3e6.ReviewAggregate) {
      return _iyppa3e6.ReviewAggregate.fromJson(data) as T;
    }
    if (t == _i4ihhays.ReviewSubmissionResult) {
      return _i4ihhays.ReviewSubmissionResult.fromJson(data) as T;
    }
    if (t == _ihz4oik8.SourcedReview) {
      return _ihz4oik8.SourcedReview.fromJson(data) as T;
    }
    if (t == _in4rmfby.Venue) {
      return _in4rmfby.Venue.fromJson(data) as T;
    }
    if (t == _i40f1a7v.VenueEvent) {
      return _i40f1a7v.VenueEvent.fromJson(data) as T;
    }
    if (t == _irph9jvr.VenueEventSyncResult) {
      return _irph9jvr.VenueEventSyncResult.fromJson(data) as T;
    }
    if (t == _ikojze8w.VenueIntelligence) {
      return _ikojze8w.VenueIntelligence.fromJson(data) as T;
    }
    if (t == _iiebe2f9.VenueOffer) {
      return _iiebe2f9.VenueOffer.fromJson(data) as T;
    }
    if (t == _iv4irqfa.VenueResolutionResult) {
      return _iv4irqfa.VenueResolutionResult.fromJson(data) as T;
    }
    if (t == _i9igsiio.VenueReview) {
      return _i9igsiio.VenueReview.fromJson(data) as T;
    }
    if (t == _isc.getType<_ivclelu9.CampusEventsSyncSummary?>()) {
      return (data != null
              ? _ivclelu9.CampusEventsSyncSummary.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_i1ppjl8j.DiscoveredPlace?>()) {
      return (data != null ? _i1ppjl8j.DiscoveredPlace.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_imhmmzbr.ExternalEventCache?>()) {
      return (data != null ? _imhmmzbr.ExternalEventCache.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_iqrdcaon.ExternalVenueCache?>()) {
      return (data != null ? _iqrdcaon.ExternalVenueCache.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_izw8z7ou.Greeting?>()) {
      return (data != null ? _izw8z7ou.Greeting.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_i7dqquud.OnlineReview?>()) {
      return (data != null ? _i7dqquud.OnlineReview.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_iyyiz9gk.OnlineReviewsResponse?>()) {
      return (data != null
              ? _iyyiz9gk.OnlineReviewsResponse.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_iyppa3e6.ReviewAggregate?>()) {
      return (data != null ? _iyppa3e6.ReviewAggregate.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_i4ihhays.ReviewSubmissionResult?>()) {
      return (data != null
              ? _i4ihhays.ReviewSubmissionResult.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_ihz4oik8.SourcedReview?>()) {
      return (data != null ? _ihz4oik8.SourcedReview.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_in4rmfby.Venue?>()) {
      return (data != null ? _in4rmfby.Venue.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_i40f1a7v.VenueEvent?>()) {
      return (data != null ? _i40f1a7v.VenueEvent.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_irph9jvr.VenueEventSyncResult?>()) {
      return (data != null
              ? _irph9jvr.VenueEventSyncResult.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_ikojze8w.VenueIntelligence?>()) {
      return (data != null ? _ikojze8w.VenueIntelligence.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_iiebe2f9.VenueOffer?>()) {
      return (data != null ? _iiebe2f9.VenueOffer.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_iv4irqfa.VenueResolutionResult?>()) {
      return (data != null
              ? _iv4irqfa.VenueResolutionResult.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_i9igsiio.VenueReview?>()) {
      return (data != null ? _i9igsiio.VenueReview.fromJson(data) : null) as T;
    }
    if (t == List<_irph9jvr.VenueEventSyncResult>) {
      return (data as List)
              .map((e) => deserialize<_irph9jvr.VenueEventSyncResult>(e))
              .toList()
          as T;
    }
    if (t == List<_i7dqquud.OnlineReview>) {
      return (data as List)
              .map((e) => deserialize<_i7dqquud.OnlineReview>(e))
              .toList()
          as T;
    }
    if (t == List<_i9igsiio.VenueReview>) {
      return (data as List)
              .map((e) => deserialize<_i9igsiio.VenueReview>(e))
              .toList()
          as T;
    }
    if (t == List<String>) {
      return (data as List).map((e) => deserialize<String>(e)).toList() as T;
    }
    if (t == List<_i40f1a7v.VenueEvent>) {
      return (data as List)
              .map((e) => deserialize<_i40f1a7v.VenueEvent>(e))
              .toList()
          as T;
    }
    if (t == List<_iiebe2f9.VenueOffer>) {
      return (data as List)
              .map((e) => deserialize<_iiebe2f9.VenueOffer>(e))
              .toList()
          as T;
    }
    if (t == List<_ihz4oik8.SourcedReview>) {
      return (data as List)
              .map((e) => deserialize<_ihz4oik8.SourcedReview>(e))
              .toList()
          as T;
    }
    if (t == _isc.getType<List<_ihz4oik8.SourcedReview>?>()) {
      return (data != null
              ? (data as List)
                    .map((e) => deserialize<_ihz4oik8.SourcedReview>(e))
                    .toList()
              : null)
          as T;
    }
    if (t == List<_i6dcurkn.DiscoveredPlace>) {
      return (data as List)
              .map((e) => deserialize<_i6dcurkn.DiscoveredPlace>(e))
              .toList()
          as T;
    }
    final modules = deserializationMetadata.modulesForDeserialization(
      t,
      className: rawDataClassName,
    );
    for (final module in modules) {
      try {
        return module.deserialize<T>(data, t);
      } on _isc.DeserializationTypeNotFoundException catch (_) {}
    }

    return super.deserialize<T>(data, t);
  }

  static String? getClassNameForType(Type type) {
    return switch (type) {
      _ivclelu9.CampusEventsSyncSummary => 'CampusEventsSyncSummary',
      _i1ppjl8j.DiscoveredPlace => 'DiscoveredPlace',
      _imhmmzbr.ExternalEventCache => 'ExternalEventCache',
      _iqrdcaon.ExternalVenueCache => 'ExternalVenueCache',
      _izw8z7ou.Greeting => 'Greeting',
      _i7dqquud.OnlineReview => 'OnlineReview',
      _iyyiz9gk.OnlineReviewsResponse => 'OnlineReviewsResponse',
      _iyppa3e6.ReviewAggregate => 'ReviewAggregate',
      _i4ihhays.ReviewSubmissionResult => 'ReviewSubmissionResult',
      _ihz4oik8.SourcedReview => 'SourcedReview',
      _in4rmfby.Venue => 'Venue',
      _i40f1a7v.VenueEvent => 'VenueEvent',
      _irph9jvr.VenueEventSyncResult => 'VenueEventSyncResult',
      _ikojze8w.VenueIntelligence => 'VenueIntelligence',
      _iiebe2f9.VenueOffer => 'VenueOffer',
      _iv4irqfa.VenueResolutionResult => 'VenueResolutionResult',
      _i9igsiio.VenueReview => 'VenueReview',
      _ => null,
    };
  }

  @override
  String? getClassNameForObject(Object? data) {
    String? className = super.getClassNameForObject(data);
    if (className != null) return className;

    if (data is Map<String, dynamic> && data['__className__'] is String) {
      return (data['__className__'] as String).replaceFirst('backend.', '');
    }

    switch (data) {
      case _ivclelu9.CampusEventsSyncSummary():
        return 'CampusEventsSyncSummary';
      case _i1ppjl8j.DiscoveredPlace():
        return 'DiscoveredPlace';
      case _imhmmzbr.ExternalEventCache():
        return 'ExternalEventCache';
      case _iqrdcaon.ExternalVenueCache():
        return 'ExternalVenueCache';
      case _izw8z7ou.Greeting():
        return 'Greeting';
      case _i7dqquud.OnlineReview():
        return 'OnlineReview';
      case _iyyiz9gk.OnlineReviewsResponse():
        return 'OnlineReviewsResponse';
      case _iyppa3e6.ReviewAggregate():
        return 'ReviewAggregate';
      case _i4ihhays.ReviewSubmissionResult():
        return 'ReviewSubmissionResult';
      case _ihz4oik8.SourcedReview():
        return 'SourcedReview';
      case _in4rmfby.Venue():
        return 'Venue';
      case _i40f1a7v.VenueEvent():
        return 'VenueEvent';
      case _irph9jvr.VenueEventSyncResult():
        return 'VenueEventSyncResult';
      case _ikojze8w.VenueIntelligence():
        return 'VenueIntelligence';
      case _iiebe2f9.VenueOffer():
        return 'VenueOffer';
      case _iv4irqfa.VenueResolutionResult():
        return 'VenueResolutionResult';
      case _i9igsiio.VenueReview():
        return 'VenueReview';
    }
    className = _iaic.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.')
          ? className
          : 'serverpod_auth_idp.$className';
    }
    className = _iacc.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.')
          ? className
          : 'serverpod_auth_core.$className';
    }
    return null;
  }

  @override
  dynamic deserializeByClassName(Map<String, dynamic> data) {
    var dataClassName = data['className'];
    if (dataClassName is! String) {
      return super.deserializeByClassName(data);
    }
    if (dataClassName == 'CampusEventsSyncSummary') {
      return deserialize<_ivclelu9.CampusEventsSyncSummary>(data['data']);
    }
    if (dataClassName == 'DiscoveredPlace') {
      return deserialize<_i1ppjl8j.DiscoveredPlace>(data['data']);
    }
    if (dataClassName == 'ExternalEventCache') {
      return deserialize<_imhmmzbr.ExternalEventCache>(data['data']);
    }
    if (dataClassName == 'ExternalVenueCache') {
      return deserialize<_iqrdcaon.ExternalVenueCache>(data['data']);
    }
    if (dataClassName == 'Greeting') {
      return deserialize<_izw8z7ou.Greeting>(data['data']);
    }
    if (dataClassName == 'OnlineReview') {
      return deserialize<_i7dqquud.OnlineReview>(data['data']);
    }
    if (dataClassName == 'OnlineReviewsResponse') {
      return deserialize<_iyyiz9gk.OnlineReviewsResponse>(data['data']);
    }
    if (dataClassName == 'ReviewAggregate') {
      return deserialize<_iyppa3e6.ReviewAggregate>(data['data']);
    }
    if (dataClassName == 'ReviewSubmissionResult') {
      return deserialize<_i4ihhays.ReviewSubmissionResult>(data['data']);
    }
    if (dataClassName == 'SourcedReview') {
      return deserialize<_ihz4oik8.SourcedReview>(data['data']);
    }
    if (dataClassName == 'Venue') {
      return deserialize<_in4rmfby.Venue>(data['data']);
    }
    if (dataClassName == 'VenueEvent') {
      return deserialize<_i40f1a7v.VenueEvent>(data['data']);
    }
    if (dataClassName == 'VenueEventSyncResult') {
      return deserialize<_irph9jvr.VenueEventSyncResult>(data['data']);
    }
    if (dataClassName == 'VenueIntelligence') {
      return deserialize<_ikojze8w.VenueIntelligence>(data['data']);
    }
    if (dataClassName == 'VenueOffer') {
      return deserialize<_iiebe2f9.VenueOffer>(data['data']);
    }
    if (dataClassName == 'VenueResolutionResult') {
      return deserialize<_iv4irqfa.VenueResolutionResult>(data['data']);
    }
    if (dataClassName == 'VenueReview') {
      return deserialize<_i9igsiio.VenueReview>(data['data']);
    }
    if (dataClassName.startsWith('serverpod_auth_idp.')) {
      return _iaic.Protocol().deserializeByClassName({
        ...data,
        'className': dataClassName.substring(19),
      });
    }
    if (dataClassName.startsWith('serverpod_auth_core.')) {
      return _iacc.Protocol().deserializeByClassName({
        ...data,
        'className': dataClassName.substring(20),
      });
    }
    return super.deserializeByClassName(data);
  }

  void _registerHostProtocols() {
    _iaic.Protocol().registerHostProtocol('backend', this);
    _iacc.Protocol().registerHostProtocol('backend', this);
  }

  @override
  String getModuleName() => 'backend';

  /// Maps any `Record`s known to this [Protocol] to their JSON representation
  ///
  /// Throws in case the record type is not known.
  ///
  /// This method will return `null` (only) for `null` inputs.
  Map<String, dynamic>? mapRecordToJson(Record? record) {
    if (record == null) {
      return null;
    }
    try {
      return _iaic.Protocol().mapRecordToJson(record);
    } catch (_) {}
    try {
      return _iacc.Protocol().mapRecordToJson(record);
    } catch (_) {}
    throw Exception('Unsupported record type ${record.runtimeType}');
  }
}
