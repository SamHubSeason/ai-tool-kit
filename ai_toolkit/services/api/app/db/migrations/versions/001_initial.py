"""Initial migration

Revision ID: 001_initial
Revises: 
Create Date: 2024-01-01 00:00:00.000000

"""
from typing import Sequence, Union

from alembic import op
import sqlalchemy as sa
from sqlalchemy.dialects import postgresql

# revision identifiers, used by Alembic.
revision: str = '001_initial'
down_revision: Union[str, None] = None
branch_labels: Union[str, Sequence[str], None] = None
depends_on: Union[str, Sequence[str], None] = None


def upgrade() -> None:
    # Tool runs table
    op.create_table(
        'tool_runs',
        sa.Column('id', postgresql.UUID(as_uuid=True), primary_key=True),
        sa.Column('user_id', sa.String(), nullable=False),
        sa.Column('tool_id', sa.String(), nullable=False),
        sa.Column('input_json', postgresql.JSON, nullable=False),
        sa.Column('status', sa.String(), nullable=False, server_default='running'),
        sa.Column('created_at', sa.DateTime(), nullable=False, server_default=sa.func.now()),
        sa.Column('completed_at', sa.DateTime(), nullable=True),
        sa.Column('meta_json', postgresql.JSON, nullable=True),
    )
    op.create_index('ix_tool_runs_user_id', 'tool_runs', ['user_id'])
    op.create_index('ix_tool_runs_tool_id', 'tool_runs', ['tool_id'])
    op.create_index('ix_tool_runs_created_at', 'tool_runs', ['created_at'])

    # Run outputs table
    op.create_table(
        'run_outputs',
        sa.Column('run_id', postgresql.UUID(as_uuid=True), primary_key=True),
        sa.Column('output_json', postgresql.JSON, nullable=False),
        sa.ForeignKeyConstraint(['run_id'], ['tool_runs.id'], ondelete='CASCADE'),
    )

    # Prepare for pgvector (documents and chunks - not used in MVP but schema ready)
    op.create_table(
        'documents',
        sa.Column('id', postgresql.UUID(as_uuid=True), primary_key=True, server_default=sa.text('gen_random_uuid()')),
        sa.Column('user_id', sa.String(), nullable=False),
        sa.Column('title', sa.String(), nullable=False),
        sa.Column('created_at', sa.DateTime(), nullable=False, server_default=sa.func.now()),
    )
    op.create_index('ix_documents_user_id', 'documents', ['user_id'])

    op.create_table(
        'document_chunks',
        sa.Column('id', postgresql.UUID(as_uuid=True), primary_key=True, server_default=sa.text('gen_random_uuid()')),
        sa.Column('document_id', postgresql.UUID(as_uuid=True), nullable=False),
        sa.Column('content', sa.Text(), nullable=False),
        sa.Column('created_at', sa.DateTime(), nullable=False, server_default=sa.func.now()),
        sa.ForeignKeyConstraint(['document_id'], ['documents.id'], ondelete='CASCADE'),
    )

    # Enable pgvector extension (will fail if not installed, but that's ok for MVP)
    op.execute('CREATE EXTENSION IF NOT EXISTS vector')


def downgrade() -> None:
    op.drop_table('document_chunks')
    op.drop_table('documents')
    op.drop_table('run_outputs')
    op.drop_table('tool_runs')
    op.execute('DROP EXTENSION IF EXISTS vector')

