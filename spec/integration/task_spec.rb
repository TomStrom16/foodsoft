require_relative '../spec_helper'

feature 'copying a task' do
  let(:user) { create(:user) }
  # the :workgroup factory builds a Group instance, load it as Workgroup for the association
  let(:workgroup) { Workgroup.find(create(:workgroup, user_ids: [user.id]).id) }
  let!(:task) do
    Task.create!(name: 'Clean the store', description: 'Mop the floor', duration: 2, required_users: 3,
                 workgroup: workgroup, due_date: Time.zone.today + 3, user_list: user.id.to_s,
                 created_by: user, current_user_id: user.id)
  end

  before { login user }

  it 'shows a copy button on the tasks page' do
    visit tasks_path
    expect(page).to have_link 'Copy task', href: new_task_path(copy_from_task_id: task)
  end

  it 'shows a copy button on the workgroup tasks page' do
    visit workgroup_tasks_path(workgroup_id: workgroup)
    expect(page).to have_link 'Copy task', href: new_task_path(copy_from_task_id: task)
  end

  it 'prefills the new task form without saving anything' do
    expect do
      visit new_task_path(copy_from_task_id: task)
    end.not_to change(Task, :count)

    expect(find_field('task_name').value).to eq 'Clean the store'
    expect(find_field('task_description').value).to eq 'Mop the floor'
    expect(find_field('task_duration').value).to eq '2'
    expect(find_field('task_required_users').value).to eq '3'
    expect(find_field('task_workgroup_id').value).to eq workgroup.id.to_s
    expect(find_field('task_due_date').value).to be_blank
    expect(find_field('task_user_list')['data-pre']).to eq '[]'
  end

  it 'creates a new task and leaves the original unchanged' do
    visit new_task_path(copy_from_task_id: task)
    fill_in 'task_name', with: 'Clean the store again'
    click_on I18n.t('helpers.submit.create', model: Task.model_name.human)

    expect(Task.count).to eq 2
    copy = Task.order(:id).last
    expect(copy.name).to eq 'Clean the store again'
    expect(copy.description).to eq 'Mop the floor'
    expect(copy.workgroup).to eq workgroup
    expect(copy.due_date).to be_nil
    expect(copy.users).to be_empty
    expect(task.reload.name).to eq 'Clean the store'
    expect(task.users).to eq [user]
  end
end
