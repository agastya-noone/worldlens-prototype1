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
import 'package:backend_server/src/generated/discovered_place.dart'
    as _i6gx09ex;
import 'package:serverpod/protocol.dart' as _isp;
import 'package:serverpod/serverpod.dart' as _is;
import 'package:serverpod_auth_core_server/serverpod_auth_core_server.dart'
    as _iacs;
import 'package:serverpod_auth_idp_server/serverpod_auth_idp_server.dart'
    as _iais;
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

class Protocol extends _is.DatabaseSerializationManager
    implements _is.DatabaseProtocolDeserializationProvider {
  Protocol._();

  factory Protocol() => _instance;

  static final Protocol _instance = Protocol._().._registerHostProtocols();

  @override
  _is.ProtocolDeserialization get deserializationMetadata =>
      _is.ProtocolDeserialization.cached(
        this,
        types: const [
          _is.getType<_ivclelu9.CampusEventsSyncSummary>,
          _is.getType<_i1ppjl8j.DiscoveredPlace>,
          _is.getType<_imhmmzbr.ExternalEventCache>,
          _is.getType<_iqrdcaon.ExternalVenueCache>,
          _is.getType<_izw8z7ou.Greeting>,
          _is.getType<_i7dqquud.OnlineReview>,
          _is.getType<_iyyiz9gk.OnlineReviewsResponse>,
          _is.getType<_iyppa3e6.ReviewAggregate>,
          _is.getType<_i4ihhays.ReviewSubmissionResult>,
          _is.getType<_ihz4oik8.SourcedReview>,
          _is.getType<_in4rmfby.Venue>,
          _is.getType<_i40f1a7v.VenueEvent>,
          _is.getType<_irph9jvr.VenueEventSyncResult>,
          _is.getType<_ikojze8w.VenueIntelligence>,
          _is.getType<_iiebe2f9.VenueOffer>,
          _is.getType<_iv4irqfa.VenueResolutionResult>,
          _is.getType<_i9igsiio.VenueReview>,
          _is.getType<_ivclelu9.CampusEventsSyncSummary?>,
          _is.getType<_i1ppjl8j.DiscoveredPlace?>,
          _is.getType<_imhmmzbr.ExternalEventCache?>,
          _is.getType<_iqrdcaon.ExternalVenueCache?>,
          _is.getType<_izw8z7ou.Greeting?>,
          _is.getType<_i7dqquud.OnlineReview?>,
          _is.getType<_iyyiz9gk.OnlineReviewsResponse?>,
          _is.getType<_iyppa3e6.ReviewAggregate?>,
          _is.getType<_i4ihhays.ReviewSubmissionResult?>,
          _is.getType<_ihz4oik8.SourcedReview?>,
          _is.getType<_in4rmfby.Venue?>,
          _is.getType<_i40f1a7v.VenueEvent?>,
          _is.getType<_irph9jvr.VenueEventSyncResult?>,
          _is.getType<_ikojze8w.VenueIntelligence?>,
          _is.getType<_iiebe2f9.VenueOffer?>,
          _is.getType<_iv4irqfa.VenueResolutionResult?>,
          _is.getType<_i9igsiio.VenueReview?>,
          _is.getType<List<_irph9jvr.VenueEventSyncResult>>,
          _is.getType<List<_i7dqquud.OnlineReview>>,
          _is.getType<List<_i9igsiio.VenueReview>>,
          _is.getType<List<String>>,
          _is.getType<List<_i40f1a7v.VenueEvent>>,
          _is.getType<List<_iiebe2f9.VenueOffer>>,
          _is.getType<List<_ihz4oik8.SourcedReview>>,
          _is.getType<List<_ihz4oik8.SourcedReview>?>,
          _is.getType<List<_i6gx09ex.DiscoveredPlace>>,
        ],
        modules: const [
          _iais.Protocol.new,
          _iacs.Protocol.new,
          _isp.Protocol.new,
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

  static List<_isp.TableDefinition> get targetTableDefinitions => [
    ..._ownTableDefinitions,
    ..._iais.Protocol().getOwnTableDefinitions(),
    ..._iacs.Protocol().getOwnTableDefinitions(),
    ..._isp.Protocol.targetTableDefinitions,
  ];

  static List<_isp.TableDefinition> get _ownTableDefinitions => [
    _isp.TableDefinition(
      name: 'external_event_cache',
      dartName: 'ExternalEventCache',
      schema: 'public',
      module: 'backend',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'venueKey',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'payload',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'refreshedAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
      ],
      foreignKeys: [],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'external_event_venue_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'venueKey',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'external_venue_cache',
      dartName: 'ExternalVenueCache',
      schema: 'public',
      module: 'backend',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'queryKey',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'venueKey',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'provider',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'externalId',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'refreshedAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
      ],
      foreignKeys: [],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'external_venue_query_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'queryKey',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'venue',
      dartName: 'Venue',
      schema: 'public',
      module: 'backend',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'venueKey',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'canonicalName',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'aliases',
          columnType: _isp.ColumnType.json,
          isNullable: false,
          dartType: 'List<String>',
        ),
        _isp.ColumnDefinition(
          name: 'category',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'address',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'latitude',
          columnType: _isp.ColumnType.doublePrecision,
          isNullable: false,
          dartType: 'double',
        ),
        _isp.ColumnDefinition(
          name: 'longitude',
          columnType: _isp.ColumnType.doublePrecision,
          isNullable: false,
          dartType: 'double',
        ),
        _isp.ColumnDefinition(
          name: 'website',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'description',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'isVerified',
          columnType: _isp.ColumnType.boolean,
          isNullable: false,
          dartType: 'bool',
        ),
        _isp.ColumnDefinition(
          name: 'createdAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
        _isp.ColumnDefinition(
          name: 'updatedAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
      ],
      foreignKeys: [],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'venue_key_unique_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'venueKey',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'venue_event',
      dartName: 'VenueEvent',
      schema: 'public',
      module: 'backend',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'venueKey',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'identityKey',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'sourceType',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'hasVerifiedDate',
          columnType: _isp.ColumnType.boolean,
          isNullable: false,
          dartType: 'bool',
        ),
        _isp.ColumnDefinition(
          name: 'title',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'description',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'startAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
        _isp.ColumnDefinition(
          name: 'endAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
        _isp.ColumnDefinition(
          name: 'sourceUrl',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'registrationUrl',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'isVerified',
          columnType: _isp.ColumnType.boolean,
          isNullable: false,
          dartType: 'bool',
        ),
        _isp.ColumnDefinition(
          name: 'createdAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
      ],
      foreignKeys: [],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'venue_event_key_dates_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'venueKey',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'startAt',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'endAt',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
        _isp.IndexDefinition(
          indexName: 'venue_event_identity_unique_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'identityKey',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'venue_offer',
      dartName: 'VenueOffer',
      schema: 'public',
      module: 'backend',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'venueKey',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'title',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'description',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'validFrom',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
        _isp.ColumnDefinition(
          name: 'validUntil',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
        _isp.ColumnDefinition(
          name: 'terms',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'redemptionUrl',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'isVerified',
          columnType: _isp.ColumnType.boolean,
          isNullable: false,
          dartType: 'bool',
        ),
        _isp.ColumnDefinition(
          name: 'createdAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
      ],
      foreignKeys: [],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'venue_offer_key_validity_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'venueKey',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'validFrom',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'validUntil',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'venue_review',
      dartName: 'VenueReview',
      schema: 'public',
      module: 'backend',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'venueKey',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'reviewerName',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'rating',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'reviewText',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'clientSubmissionId',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'createdAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
      ],
      foreignKeys: [],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'venue_review_key_created_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'venueKey',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'createdAt',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
        _isp.IndexDefinition(
          indexName: 'venue_review_client_submission_unique_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'clientSubmissionId',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
  ];

  static String? getClassNameFromObjectJson(dynamic data) =>
      _is.ProtocolDeserialization.readClassName(data);

  @override
  T deserialize<T>(
    dynamic data, [
    Type? t,
  ]) {
    t ??= T;
    final rawDataClassName = _is.ProtocolDeserialization.readClassName(data);
    final dataClassName = rawDataClassName;
    if (dataClassName != null && dataClassName != getClassNameForType(t)) {
      try {
        return deserializeByClassName({
          'className': dataClassName,
          'data': data,
        });
      } on _is.DeserializationClassNameNotFoundException catch (_) {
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
    if (t == _is.getType<_ivclelu9.CampusEventsSyncSummary?>()) {
      return (data != null
              ? _ivclelu9.CampusEventsSyncSummary.fromJson(data)
              : null)
          as T;
    }
    if (t == _is.getType<_i1ppjl8j.DiscoveredPlace?>()) {
      return (data != null ? _i1ppjl8j.DiscoveredPlace.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_imhmmzbr.ExternalEventCache?>()) {
      return (data != null ? _imhmmzbr.ExternalEventCache.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_iqrdcaon.ExternalVenueCache?>()) {
      return (data != null ? _iqrdcaon.ExternalVenueCache.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_izw8z7ou.Greeting?>()) {
      return (data != null ? _izw8z7ou.Greeting.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_i7dqquud.OnlineReview?>()) {
      return (data != null ? _i7dqquud.OnlineReview.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_iyyiz9gk.OnlineReviewsResponse?>()) {
      return (data != null
              ? _iyyiz9gk.OnlineReviewsResponse.fromJson(data)
              : null)
          as T;
    }
    if (t == _is.getType<_iyppa3e6.ReviewAggregate?>()) {
      return (data != null ? _iyppa3e6.ReviewAggregate.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_i4ihhays.ReviewSubmissionResult?>()) {
      return (data != null
              ? _i4ihhays.ReviewSubmissionResult.fromJson(data)
              : null)
          as T;
    }
    if (t == _is.getType<_ihz4oik8.SourcedReview?>()) {
      return (data != null ? _ihz4oik8.SourcedReview.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_in4rmfby.Venue?>()) {
      return (data != null ? _in4rmfby.Venue.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_i40f1a7v.VenueEvent?>()) {
      return (data != null ? _i40f1a7v.VenueEvent.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_irph9jvr.VenueEventSyncResult?>()) {
      return (data != null
              ? _irph9jvr.VenueEventSyncResult.fromJson(data)
              : null)
          as T;
    }
    if (t == _is.getType<_ikojze8w.VenueIntelligence?>()) {
      return (data != null ? _ikojze8w.VenueIntelligence.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_iiebe2f9.VenueOffer?>()) {
      return (data != null ? _iiebe2f9.VenueOffer.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_iv4irqfa.VenueResolutionResult?>()) {
      return (data != null
              ? _iv4irqfa.VenueResolutionResult.fromJson(data)
              : null)
          as T;
    }
    if (t == _is.getType<_i9igsiio.VenueReview?>()) {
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
    if (t == _is.getType<List<_ihz4oik8.SourcedReview>?>()) {
      return (data != null
              ? (data as List)
                    .map((e) => deserialize<_ihz4oik8.SourcedReview>(e))
                    .toList()
              : null)
          as T;
    }
    if (t == List<_i6gx09ex.DiscoveredPlace>) {
      return (data as List)
              .map((e) => deserialize<_i6gx09ex.DiscoveredPlace>(e))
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
      } on _is.DeserializationTypeNotFoundException catch (_) {}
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
    className = _iais.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.')
          ? className
          : 'serverpod_auth_idp.$className';
    }
    className = _iacs.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.')
          ? className
          : 'serverpod_auth_core.$className';
    }
    className = _isp.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.') ? className : 'serverpod.$className';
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
      return _iais.Protocol().deserializeByClassName({
        ...data,
        'className': dataClassName.substring(19),
      });
    }
    if (dataClassName.startsWith('serverpod_auth_core.')) {
      return _iacs.Protocol().deserializeByClassName({
        ...data,
        'className': dataClassName.substring(20),
      });
    }
    if (dataClassName.startsWith('serverpod.')) {
      return _isp.Protocol().deserializeByClassName({
        ...data,
        'className': dataClassName.substring(10),
      });
    }
    return super.deserializeByClassName(data);
  }

  void _registerHostProtocols() {
    _iais.Protocol().registerHostProtocol('backend', this);
    _iacs.Protocol().registerHostProtocol('backend', this);
  }

  @override
  _is.Table? getTableForType(Type t) {
    {
      var table = _iais.Protocol().getTableForType(t);
      if (table != null) {
        return table;
      }
    }
    {
      var table = _iacs.Protocol().getTableForType(t);
      if (table != null) {
        return table;
      }
    }
    {
      var table = _isp.Protocol().getTableForType(t);
      if (table != null) {
        return table;
      }
    }
    switch (t) {
      case _imhmmzbr.ExternalEventCache:
        return _imhmmzbr.ExternalEventCache.t;
      case _iqrdcaon.ExternalVenueCache:
        return _iqrdcaon.ExternalVenueCache.t;
      case _in4rmfby.Venue:
        return _in4rmfby.Venue.t;
      case _i40f1a7v.VenueEvent:
        return _i40f1a7v.VenueEvent.t;
      case _iiebe2f9.VenueOffer:
        return _iiebe2f9.VenueOffer.t;
      case _i9igsiio.VenueReview:
        return _i9igsiio.VenueReview.t;
    }
    return null;
  }

  @override
  List<_isp.TableDefinition> getTargetTableDefinitions() =>
      targetTableDefinitions;

  @override
  List<_isp.TableDefinition> getOwnTableDefinitions() => _ownTableDefinitions;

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
      return _iais.Protocol().mapRecordToJson(record);
    } catch (_) {}
    try {
      return _iacs.Protocol().mapRecordToJson(record);
    } catch (_) {}
    throw Exception('Unsupported record type ${record.runtimeType}');
  }
}
