/// Eden UI for Flutter — a component library ported from the Eden UI Rails framework.
library;

// Accessibility contract
// `EdenInputModality` is a property of a SURFACE (what input it takes), not of
// the test framework, so it ships here rather than behind `testing.dart` —
// which imports `package:flutter_test` and must never reach a release graph.
// `testing.dart` re-exports it.
export 'src/a11y/eden_input_modality.dart';

// Tokens
export 'src/tokens/colors.dart';
export 'src/tokens/glyph_ink.dart';
export 'src/tokens/spacing.dart';
export 'src/tokens/radii.dart';
export 'src/tokens/shadows.dart';
export 'src/tokens/durations.dart';
export 'src/tokens/typography.dart';

// Theme
export 'src/theme/eden_theme.dart';
// The opt-out from the theme above, for a field whose PARENT owns the chrome.
// Ships beside the theme rather than with the widgets because it is the
// theme's own escape hatch, and a consumer building a card with a field in it
// needs it as much as this library does.
export 'src/theme/eden_bare_field_theme.dart';

// Widgets
export 'src/widgets/eden_button.dart';
export 'src/widgets/eden_card.dart';
export 'src/widgets/eden_badge.dart';
export 'src/widgets/eden_alert.dart';
export 'src/widgets/eden_avatar.dart';
export 'src/widgets/eden_input.dart';
export 'src/widgets/eden_toggle.dart';
export 'src/widgets/eden_progress.dart';
export 'src/widgets/eden_divider.dart';
export 'src/widgets/eden_spinner.dart';
export 'src/widgets/eden_skeleton.dart';
export 'src/widgets/eden_tooltip.dart';
export 'src/widgets/eden_stat_card.dart';
export 'src/widgets/eden_empty_state.dart';
export 'src/widgets/eden_description_list.dart';
export 'src/widgets/eden_data_table.dart';
export 'src/widgets/eden_tabs.dart';
export 'src/widgets/eden_page_header.dart';
export 'src/widgets/eden_section_header.dart';
export 'src/widgets/eden_select.dart';
export 'src/widgets/eden_settings_section.dart';
export 'src/widgets/eden_toast.dart';
export 'src/widgets/eden_stepper.dart';
export 'src/widgets/eden_pagination.dart';
export 'src/widgets/eden_banner.dart';
export 'src/widgets/eden_modal.dart';
export 'src/widgets/eden_drawer.dart';
export 'src/widgets/eden_search_input.dart';
export 'src/widgets/eden_dropdown.dart';
export 'src/widgets/eden_chat_bubble.dart';
export 'src/widgets/eden_accordion.dart';
export 'src/widgets/eden_list_group.dart';
export 'src/widgets/eden_kanban.dart';
export 'src/widgets/eden_calendar.dart';
export 'src/widgets/eden_timeline.dart';
export 'src/widgets/eden_bottom_nav.dart';
export 'src/widgets/eden_breadcrumb.dart';
export 'src/widgets/eden_rating.dart';
export 'src/widgets/eden_code_block.dart';
export 'src/widgets/eden_kbd.dart';
export 'src/widgets/eden_notification_list.dart';
export 'src/widgets/eden_typing_indicator.dart';
export 'src/widgets/eden_task_list.dart';
export 'src/widgets/eden_error_page.dart';
export 'src/widgets/eden_indicator.dart';
export 'src/widgets/eden_carousel.dart';
export 'src/widgets/eden_diagram/eden_diagram_exports.dart';
export 'src/widgets/eden_layout/eden_layout_exports.dart';
// Eden UI v3 phone shell — the data-agnostic header and Places frame.
export 'src/widgets/eden_phone_shell/eden_phone_shell_exports.dart';
// Eden UI v3 field parts — opt-in restyles of the field widgets (#80).
export 'src/widgets/eden_field_v3/eden_field_v3_exports.dart';
export 'src/widgets/eden_v3/eden_v3_exports.dart';
// Data-display components — the widgets a headless agent addresses by
// `component_id`. See eden_data_display_exports.dart.
export 'src/widgets/eden_data_display/eden_data_display_exports.dart';
export 'src/widgets/support_panel/eden_support_panel_exports.dart';

// Advanced widgets
export 'src/widgets/eden_data_grid.dart';
export 'src/widgets/eden_date_picker.dart';
export 'src/widgets/eden_multi_select.dart';
export 'src/widgets/eden_combobox.dart';
export 'src/widgets/eden_file_upload.dart';
export 'src/widgets/eden_rich_text_editor.dart';
export 'src/widgets/eden_chart.dart';
export 'src/widgets/eden_bottom_sheet.dart';
export 'src/widgets/eden_form.dart';
export 'src/widgets/eden_command_palette.dart';

// Utility & selection widgets
export 'src/widgets/eden_confirm_dialog.dart';
export 'src/widgets/eden_oauth_buttons.dart';
export 'src/widgets/eden_async_form_scaffold.dart';
export 'src/widgets/eden_inline_error_banner.dart';
export 'src/widgets/eden_paywall_dialog.dart';
export 'src/widgets/eden_theme_selector.dart';
export 'src/widgets/eden_document_status_badge.dart';
export 'src/widgets/eden_label_picker.dart';
export 'src/widgets/eden_workspace_switcher.dart';
export 'src/widgets/eden_quick_date_range.dart';
export 'src/widgets/eden_export_button.dart';
export 'src/widgets/eden_json_viewer.dart';
export 'src/widgets/eden_masked_text.dart';
export 'src/widgets/eden_status_badge.dart';

// Messaging
export 'src/widgets/eden_message_bubble.dart';
export 'src/widgets/eden_message_input.dart';
export 'src/widgets/eden_reaction_bar.dart';
export 'src/widgets/eden_link_preview.dart';
export 'src/widgets/eden_attachment_preview.dart';
export 'src/widgets/eden_mention_overlay.dart';

// Content & Navigation
export 'src/widgets/eden_date_separator.dart';
export 'src/widgets/eden_conversation_tile.dart';
export 'src/widgets/eden_markdown_editor.dart';
export 'src/widgets/eden_search_result_card.dart';
export 'src/widgets/eden_sources_footer.dart';
export 'src/widgets/eden_file_list_tile.dart';

// Animations
export 'src/widgets/eden_bouncing_dots.dart';
export 'src/widgets/eden_pulsing_wrapper.dart';
export 'src/widgets/eden_streaming_indicator.dart';

// DevFlow — Infrastructure & DevOps
export 'src/widgets/eden_service_row.dart';
export 'src/widgets/eden_port_row.dart';
export 'src/widgets/eden_domain_row.dart';
export 'src/widgets/eden_certificate_card.dart';
export 'src/widgets/eden_health_check.dart';

// DevFlow — Log & Terminal
export 'src/widgets/eden_log_viewer.dart';
export 'src/widgets/eden_terminal_output.dart';

// DevFlow — Account & Proxy
export 'src/widgets/eden_account_card.dart';
export 'src/widgets/eden_request_log.dart';

// DevFlow — Project & Workflow
export 'src/widgets/eden_project_card.dart';
export 'src/widgets/eden_objective_progress.dart';
export 'src/widgets/eden_workflow_stepper.dart';

// DevFlow — Environment & Config
export 'src/widgets/eden_env_editor.dart';
export 'src/widgets/eden_key_value_table.dart';
export 'src/widgets/eden_secret_field.dart';

// DevFlow — Email & Communication
export 'src/widgets/eden_email_row.dart';
export 'src/widgets/eden_email_viewer.dart';

// DevFlow — Package & Tool Management
export 'src/widgets/eden_package_row.dart';
export 'src/widgets/eden_tool_card.dart';

// DevFlow — Polling & Real-time
export 'src/widgets/eden_polling_container.dart';
export 'src/widgets/eden_live_indicator.dart';

// Git — Commits, Issues & Labels
export 'src/widgets/eden_commit_row.dart';
export 'src/widgets/eden_commit_detail.dart';
export 'src/widgets/eden_issue_row.dart';
export 'src/widgets/eden_issue_detail.dart';
export 'src/widgets/eden_label_badge.dart';
export 'src/widgets/eden_milestone_card.dart';

// DevFlow — CI/CD Pipeline & Deployment
export 'src/widgets/eden_pipeline_graph.dart';
export 'src/widgets/eden_job_card.dart';
export 'src/widgets/eden_job_log.dart';
export 'src/widgets/eden_check_status_row.dart';
export 'src/widgets/eden_environment_card.dart';
export 'src/widgets/eden_deployment_timeline.dart';

// DevFlow — Charts & Roadmaps
export 'src/widgets/eden_contribution_graph.dart';
export 'src/widgets/eden_burndown_chart.dart';
export 'src/widgets/eden_code_frequency_chart.dart';
export 'src/widgets/eden_value_stream_map.dart';
export 'src/widgets/eden_roadmap_view.dart';

// Agent & Planning
export 'src/widgets/eden_agent_run_card.dart';
export 'src/widgets/eden_plan_viewer.dart';
export 'src/widgets/eden_agent_decision_log.dart';

// Project Management
export 'src/widgets/eden_epic_card.dart';
export 'src/widgets/eden_project_table.dart';

// Git — Source Code & Repository
export 'src/widgets/eden_file_tree.dart';
export 'src/widgets/eden_blame_view.dart';
export 'src/widgets/eden_branch_selector.dart';
export 'src/widgets/eden_diff_viewer.dart';
export 'src/widgets/eden_file_diff_header.dart';
export 'src/widgets/eden_suggestion_block.dart';

// Git — Pull Requests & Code Review
export 'src/widgets/eden_pull_request_row.dart';
export 'src/widgets/eden_pull_request_detail.dart';
export 'src/widgets/eden_reviewer_list.dart';
export 'src/widgets/eden_merge_controls.dart';
export 'src/widgets/eden_review_comment.dart';
export 'src/widgets/eden_review_summary.dart';
export 'src/widgets/eden_conversation_thread.dart';

// DevFlow — Security & Compliance
export 'src/widgets/eden_vulnerability_row.dart';
export 'src/widgets/eden_security_alert.dart';
export 'src/widgets/eden_compliance_badge.dart';
export 'src/widgets/eden_feature_flag_row.dart';
export 'src/widgets/eden_incident_card.dart';
export 'src/widgets/eden_error_tracker.dart';
export 'src/widgets/eden_terraform_state_card.dart';

// DevFlow — Releases & Registry
export 'src/widgets/eden_release_card.dart';
export 'src/widgets/eden_changelog_section.dart';
export 'src/widgets/eden_registry_row.dart';
export 'src/widgets/eden_tag_list.dart';

// DevFlow — Collaboration
export 'src/widgets/eden_design_diff_viewer.dart';
export 'src/widgets/eden_discussion_thread.dart';

// AOHealth — Wireframe foundation widgets
export 'src/widgets/eden_progress_ring.dart';
export 'src/widgets/eden_chip.dart';
export 'src/widgets/eden_segmented_control.dart';
export 'src/widgets/eden_settings_tile.dart';

// Trades — Enterprise UI Components
export 'src/widgets/eden_qr_code.dart';
export 'src/widgets/eden_scheduler.dart';
export 'src/widgets/eden_document_viewer.dart';
export 'src/widgets/eden_signature_pad.dart';
export 'src/widgets/eden_form_wizard.dart';
export 'src/widgets/eden_approval_queue.dart';
export 'src/widgets/eden_photo_gallery.dart';
export 'src/widgets/eden_checklist_builder.dart';
export 'src/widgets/eden_permission_matrix.dart';
export 'src/widgets/eden_sync_indicator.dart';
export 'src/widgets/eden_activity_feed.dart';
// `EdenMapMarker` is hidden so the new map-provider `EdenMapMarker`
// (Wave A — Map provider interface) becomes the canonical type exported
// by the barrel. Consumers still needing the legacy shape can import
// `package:eden_ui_flutter/src/widgets/eden_map_view.dart` directly.
export 'src/widgets/eden_map_view.dart' hide EdenMapMarker;
export 'src/widgets/eden_barcode_scanner.dart';

// Pages
export 'src/pages/eden_support_panel_demo_page.dart';
export 'src/pages/eden_profile_page.dart';
export 'src/pages/eden_settings_page.dart';
export 'src/pages/eden_splash_page.dart';
export 'src/pages/eden_onboarding_page.dart';
export 'src/pages/eden_maintenance_page.dart';
export 'src/pages/eden_login_page.dart';
export 'src/pages/eden_signup_page.dart';
export 'src/pages/eden_forgot_password_page.dart';
export 'src/pages/eden_reset_password_page.dart';

// Wave A — Cross-vertical scaffolds
export 'src/widgets/eden_list_page_scaffold.dart';
export 'src/widgets/eden_detail_header.dart';
export 'src/widgets/eden_detail_page_scaffold.dart';

// Wave A — Map provider interface (A4 dependency; reference impl ships separately)
export 'src/widgets/map_providers/eden_map_types.dart';
export 'src/widgets/map_providers/eden_map_provider.dart';
export 'src/widgets/map_providers/eden_map_provider_test_double.dart';

// Wave A — Cross-vertical primitives
export 'src/widgets/eden_authenticated_image.dart';
export 'src/widgets/eden_currency_display.dart';
export 'src/widgets/eden_membership_tier_badge.dart';
export 'src/widgets/eden_network_status_bar.dart';
export 'src/widgets/eden_otp_input.dart';
export 'src/widgets/eden_phone_input.dart';

// Wave A — Cross-vertical composers
export 'src/widgets/eden_consent_flow.dart';
export 'src/widgets/eden_intake_form.dart';
export 'src/widgets/eden_role_dashboard_shell.dart';

// Wave A — Onboarding triplet
export 'src/widgets/eden_starter_template_card.dart';
export 'src/widgets/eden_contextual_tip.dart';
export 'src/widgets/eden_app_tour_overlay.dart';

// Wave A — Cross-vertical primitives (offline + nav)
export 'src/widgets/eden_offline_queue_viewer.dart';
export 'src/widgets/eden_quick_action_bar.dart';

// Wave A — Address & map components
export 'src/widgets/eden_address_input.dart';
export 'src/widgets/eden_map_preview.dart';

// Companion Shell Foundation (objective 002)
export 'src/widgets/eden_app_mode.dart';
export 'src/widgets/eden_adaptive_layout.dart';
export 'src/widgets/eden_ux_mode_toggle.dart';
export 'src/widgets/eden_field_view_gate.dart';
export 'src/widgets/eden_gps_status_indicator.dart';
export 'src/widgets/eden_companion_shell.dart';

// Phase 1 — Status & state primitives (objective 003)
export 'src/widgets/eden_urgency_badge.dart';
export 'src/widgets/eden_pipeline_badge.dart';
export 'src/widgets/eden_approval_status_badge.dart';
export 'src/widgets/eden_stock_level_indicator.dart';

// Phase 1 — Dashboard composites (objective 003)
export 'src/widgets/eden_cost_summary_card.dart';
export 'src/widgets/eden_activity_feed_item.dart';
export 'src/widgets/eden_blocking_alerts.dart';
export 'src/widgets/eden_media_row.dart';
export 'src/widgets/eden_placeholder_page.dart';

// Phase 1 — AI surface (objective 003)
export 'src/widgets/eden_ai/eden_ai_models.dart';
export 'src/widgets/eden_ai/eden_insight_card.dart';
export 'src/widgets/eden_ai/eden_ai_panel.dart';
export 'src/widgets/eden_ai/eden_ai_collapsible_section.dart';
export 'src/widgets/eden_ai/eden_persona_selector.dart';
export 'src/widgets/eden_ai/eden_chat_streaming_callbacks.dart';
export 'src/widgets/eden_ai/eden_chat_message_bubble.dart';
export 'src/widgets/eden_ai/eden_agent_chat.dart';
export 'src/widgets/eden_ai/eden_ai_insight_slot.dart';

// Objective 004 — EdenScheduler Enhancement Wave 1
export 'src/widgets/scheduler/scheduler_models.dart';
export 'src/widgets/scheduler/scheduler_controller.dart';
export 'src/widgets/scheduler/scheduler_time_math.dart';
export 'src/widgets/scheduler/scheduler_toolbar.dart';

// Objective 004 — EdenScheduler Enhancement Wave 2
export 'src/widgets/scheduler/scheduler_day_view.dart';
export 'src/widgets/scheduler/scheduler_week_view.dart';
export 'src/widgets/scheduler/scheduler_month_view.dart';
export 'src/widgets/scheduler/scheduler_list_view.dart';

// Objective 004 — EdenScheduler Enhancement Wave 3
export 'src/widgets/scheduler/scheduler_event_block.dart';
export 'src/widgets/scheduler/scheduler_mobile_view.dart';
export 'src/widgets/scheduler/scheduler_swimlane_view.dart';
export 'src/widgets/scheduler/scheduler_all_day_row.dart';
export 'src/widgets/scheduler/scheduler_conflict_layout.dart';
export 'src/widgets/scheduler/scheduler_conflict_banner.dart';
export 'src/widgets/scheduler/scheduler_pick_mode.dart';

// Objective 004 — EdenScheduler Enhancement Wave 4
export 'src/widgets/scheduler/scheduler_sidebar.dart';
export 'src/widgets/scheduler/scheduler_dialogs.dart';
export 'src/widgets/scheduler/scheduler_performance.dart';

// Objective 005 — B-Fuel components Wave 1
export 'src/widgets/eden_tank_gauge.dart';
export 'src/widgets/eden_route_stop_list.dart';

// Objective 005 — B-Fuel components Wave 2
export 'src/widgets/eden_meter_reading_entry.dart';
export 'src/widgets/eden_hazmat_doc_viewer.dart';

// Objective 005 — B-Fuel components Wave 3
export 'src/widgets/eden_fuel_price_ticker.dart';
export 'src/widgets/eden_truck_inventory_card.dart';

// Objective 007 — B-Trades-A field/companion pages
export 'src/widgets/eden_mobile_quick_access_grid.dart';
export 'src/widgets/eden_mobile_ai_fab.dart';
export 'src/widgets/eden_mobile_ai_chat_sheet.dart';
export 'src/widgets/eden_check_in_page.dart';
export 'src/widgets/eden_location_map_page.dart';
export 'src/widgets/eden_signature_capture_page.dart';

// ─────────── Objective 006 — Process canvas Wave 1 ───────────
export 'src/widgets/eden_process_canvas/eden_process_canvas_exports.dart';
export 'src/widgets/eden_photo_capture_page.dart';
export 'src/widgets/eden_packout_page.dart';
export 'src/widgets/eden_inspection_form_page.dart';

// Utils
export 'src/utils/responsive.dart';

// ─────────── Objective 009 — Vertical Theme System ───────────
export 'src/theme/eden_theme_profile.dart';
export 'src/theme/eden_theme_profile_scope.dart';
export 'src/theme/eden_status_palette.dart';
export 'src/theme/eden_brand_preset.dart';
export 'src/theme/eden_brand_swatch.dart';
export 'src/theme/eden_profile_fonts.dart';
export 'src/theme/eden_adaptive_theme.dart';
export 'src/theme/brand/eden_brand_contrast.dart';
export 'src/theme/brand/eden_brand_tokens.dart';
export 'src/theme/brand/eden_brand_selection.dart';
export 'src/theme/brand/eden_field_tokens.dart';
export 'src/theme/brand/eden_surface_v3_tokens.dart';
export 'src/theme/brand/eden_brand_fonts.dart';
export 'src/theme/brand/eden_brand_font_loader.dart';
export 'src/theme/brand/eden_brand_font_licenses.dart';

// ─────────── Objective 011 — Compliance overlay primitives Wave 1 ───────────
export 'src/widgets/eden_classification_banner.dart';
export 'src/widgets/eden_uswds_banner.dart';
export 'src/widgets/eden_agency_identifier.dart';

// ─────────── Objective 011 — Compliance overlay primitives Wave 2 ───────────
export 'src/widgets/eden_cac_piv_button.dart';
export 'src/widgets/eden_mfa_hardware_token.dart';

// ─────────── Objective 011 — Compliance overlay primitives Wave 3 ───────────
export 'src/widgets/eden_memorable_date.dart';
export 'src/widgets/eden_language_selector.dart';

// ─────────── Objective 011 — Compliance overlay primitives Wave 4 ───────────
export 'src/widgets/eden_section508_audit.dart';
export 'src/widgets/eden_audit_log_viewer.dart';

// ─────────── Objective 011 — Compliance overlay primitives Wave 5 ───────────
export 'src/widgets/eden_foia_request_card.dart';
export 'src/widgets/eden_case_file_shell.dart';

// Objective 010 — Visual Polish Pass Wave 1 (Foundation tokens)
export 'src/tokens/springs.dart';

// Objective 010 — Visual Polish Pass Wave 2 (M3 Expressive batch)
export 'src/widgets/eden_button_group.dart';
export 'src/widgets/eden_split_button.dart';
export 'src/widgets/eden_fab_menu.dart';
export 'src/widgets/eden_loading_indicator.dart';

// Objective 010 — Visual Polish Pass Wave 3 (Density + polish)
export 'src/widgets/eden_skeleton_scope.dart';
export 'src/widgets/eden_status_dot_overlay.dart';

// ─────────── Objective 012 — Cross-vertical commerce primitives Wave 1 ───────────
export 'src/widgets/eden_line_item_editor.dart';
export 'src/widgets/eden_aggregate_kpi_strip.dart';

// ─────────── Objective 012 — Cross-vertical commerce primitives Wave 2 ───────────
export 'src/widgets/eden_payment_entry.dart';
export 'src/widgets/eden_split_tender.dart';

// ─────────── Objective 012 — Cross-vertical commerce primitives Wave 3 ───────────
// EdenSparkline / EdenBarChart / EdenPieChart / EdenDonutChart all ship
// via the existing `export 'src/widgets/eden_chart.dart'` line above
// (no new export lines required — Wave 3 adds test coverage + additive
// constructor params + the EdenDonutChart wrapper widget, all inside
// the already-exported eden_chart.dart).

// ─────────── Objective 013 — B-Medical clinical primitives Wave 1 ───────────
export 'src/widgets/eden_vitals_row.dart';
export 'src/widgets/eden_medication_list.dart';
export 'src/widgets/eden_lab_result_table.dart';
export 'src/widgets/eden_problem_list.dart';
export 'src/widgets/eden_allergy_list.dart';

// ─────────── Objective 013 — B-Medical clinical primitives Wave 2 ───────────
export 'src/widgets/eden_soap_note.dart';
export 'src/widgets/eden_chart_timeline.dart';

// ─────────── Objective 013 — B-Medical clinical primitives Wave 3 ───────────
export 'src/widgets/eden_patient_chart_scaffold.dart';
export 'src/widgets/eden_visit_encounter_scaffold.dart';

// ─────────── Objective 014 — B-Retail back-office + cross-vertical polish ───────────
// Wave 1
export 'src/widgets/eden_quick_add_product_grid.dart';
export 'src/widgets/eden_receipt_preview.dart';
export 'src/widgets/eden_inventory_row_editor.dart';
// Wave 2
export 'src/widgets/eden_receiving_flow.dart';
export 'src/widgets/eden_sales_analytics_scaffold.dart';
// Wave 3
export 'src/widgets/eden_pos_register_scaffold.dart';

// ─────────── Objective 015 — Cross-vertical commerce completer Wave 1 ───────────
export 'src/widgets/eden_tipping_selector.dart';
export 'src/widgets/eden_tip_split_editor.dart';
export 'src/widgets/eden_commissions_editor.dart';

// ─────────── Objective 015 — Cross-vertical commerce completer Wave 2 ───────────
export 'src/widgets/eden_gift_card_manager.dart';
export 'src/widgets/eden_time_clock.dart';
export 'src/widgets/eden_time_card.dart';
export 'src/widgets/eden_promotion_author.dart';
export 'src/widgets/eden_promotion_apply.dart';

// ─────────── Objective 015 — Cross-vertical commerce completer Wave 3 ───────────
export 'src/widgets/eden_cash_drawer_close.dart';
export 'src/widgets/eden_checkout_sheet.dart';
export 'src/widgets/eden_xz_report.dart';
export 'src/widgets/eden_shift_close.dart';

// ─────────── Objective 016 — Salon-Specific Commerce Wave 1 ───────────
export 'src/widgets/eden_service_catalog_tile.dart';
export 'src/widgets/eden_intake_form_builder.dart';
export 'src/widgets/eden_client_sms_thread.dart';

// ─────────── Objective 016 — Salon-Specific Commerce Wave 2 ───────────
export 'src/widgets/eden_time_slot_picker.dart';
export 'src/widgets/eden_staff_schedule.dart';
export 'src/widgets/eden_staff_capability_matrix.dart';

// ─────────── Objective 016 — Salon-Specific Commerce Wave 3 ───────────
export 'src/widgets/eden_membership_manager.dart';
export 'src/widgets/eden_package_redeem.dart';

// ─────────── Objective 017 — Medical Eden Notes SKU Wave 1 ───────────
export 'src/widgets/eden_avs_generator.dart';
export 'src/widgets/eden_insurance_card.dart';
export 'src/widgets/eden_appointment_status_flow.dart';

// ─────────── Objective 017 — Medical Eden Notes SKU Wave 2 ───────────
export 'src/widgets/eden_eligibility_result_card.dart';
export 'src/widgets/eden_secure_messaging_thread.dart';

// ─────────── Objective 018 — Retail-Specific Polish Wave 1 ───────────
export 'src/widgets/eden_loyalty_member_detail.dart';
export 'src/widgets/eden_store_credit_ledger.dart';
export 'src/widgets/eden_gift_card_balance_lookup.dart';

// ─────────── Objective 018 — Retail-Specific Polish Wave 2 ───────────
export 'src/widgets/eden_refund_flow.dart';
export 'src/widgets/eden_layaway_flow.dart';
export 'src/widgets/eden_store_transfer.dart';

// ─────────── Objective 019 — Trades polish + Fuel quick wins Wave 1 ───────────
export 'src/widgets/eden_price_book_builder.dart';
export 'src/widgets/eden_dispatch_page.dart';
export 'src/widgets/eden_route_optimization_result.dart';
export 'src/widgets/eden_delivery_variance_card.dart';

// ─────────── Objective 019 — Trades polish + Fuel quick wins Wave 2 ───────────
export 'src/widgets/eden_equipment_record_card.dart';
export 'src/widgets/eden_warranty_claim.dart';
export 'src/widgets/eden_fuel_card_payment_entry.dart';
export 'src/widgets/eden_tank_fleet_map.dart';

// ─────────── Objective 020 — A4-b Visual Workflow Designer ───────────
export 'src/widgets/eden_workflow_canvas/eden_workflow_canvas_exports.dart';

// ─────────── Objective 021 — A4-c Template Block Builder ───────────
export 'src/widgets/eden_template_builder/eden_template_builder_exports.dart';

// ─────────── CMS Media — Upstreamed from eden-biz ───────────
// Generic presigned-URL upload modal used by CMS, mobile ID capture, receipt capture.
// The caller injects uploadFn + pickFileFn as callbacks; no Riverpod/ConnectRPC here.
export 'src/widgets/eden_media_picker_view.dart';

// ─────────── Upstream — Schema-driven form primitive ───────────
export 'src/widgets/eden_schema_form.dart';

// ─────────── Objective 040 — Autofill + Universal Copy/Paste ───────────
// EdenFieldPurpose resolves autofillHints + keyboardType + obscureText +
// textInputAction + textCapitalization as ONE consistent set, so the documented
// hint<->keyboardType coupling (editable_text.dart:1855) and the platform
// hint-order divergence (autofill.dart:688) cannot be got wrong by a caller.
export 'src/widgets/eden_field_purpose.dart';

// EdenSelectableRegion makes a subtree's text drag-selectable and, on web, makes
// Flutter's own context menu appear at all. EdenAutofillScope is the other half
// of autofill: hints make a field FILLABLE, but nothing is ever SAVED without
// finishAutofillContext. eden_tsv exists because SelectionArea concatenates
// fragments in tree order with no cell delimiters, so drag-copying a table is
// unusable and tabular surfaces need an explicit TSV action as well.
// Web apps await edenPrepareSelectableRegionForWeb() before runApp so no
// SelectableRegion (the app's own included) sees BrowserContextMenu.enabled
// flip after its first build.
export 'src/widgets/eden_selectable_region.dart';
export 'src/widgets/eden_autofill_scope.dart';
export 'src/utils/eden_tsv.dart';

// The web-only autofill GEOMETRY shim. Correct hints are still not enough on
// web: the engine collapses every non-focused autofill input to 0x0
// (text_editing.dart _styleAutofillElements, shouldHideElement:
// !isSafariDesktopStrategy), and password managers skip invisible fields, so
// the password field is never seen. EdenAutofillScope installs this itself;
// it is exported so a consumer can reach the opt-out flag
// (edenWebAutofillFixEnabled = false, before the first scope mounts).
export 'src/utils/eden_web_autofill_fix.dart';
